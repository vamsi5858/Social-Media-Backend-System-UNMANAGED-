" 1. Global Buffer Definition
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_buffer,
             user  TYPE TABLE OF zuser_057 WITH EMPTY KEY,
             posts TYPE TABLE OF zpost_057 WITH EMPTY KEY,
           END OF ty_buffer.

    CLASS-DATA mt_buffer TYPE ty_buffer.

    " Helper types for READ/RBA methods to avoid 'CORRESPONDING' ambiguity
    TYPES tt_users_mapped TYPE TABLE FOR READ RESULT ZI_USER_057.
    TYPES tt_posts_mapped TYPE TABLE FOR READ RESULT ZI_USER_057\_Posts.
ENDCLASS.

" 2. User (Parent) Behavior Implementation
CLASS lhc_User DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR User RESULT result.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE User.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE User.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE User.
    METHODS read FOR READ
      IMPORTING keys FOR READ User RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK User.
    METHODS rba_Posts FOR READ
      IMPORTING keys_rba FOR READ User\_Posts FULL result_requested RESULT result LINK association_links.
    METHODS cba_Posts FOR MODIFY
      IMPORTING entities_cba FOR CREATE User\_Posts.
ENDCLASS.

CLASS lhc_User IMPLEMENTATION.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      DATA(ls_user) = CORRESPONDING zuser_057( <ls_entity> MAPPING FROM ENTITY ).
      GET TIME STAMP FIELD ls_user-created_at.
      ls_user-last_changed_at = ls_user-created_at.
      ls_user-last_changed_at_max = ls_user-created_at.
      INSERT ls_user INTO TABLE lcl_buffer=>mt_buffer-user.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      SELECT SINGLE * FROM zuser_057 WHERE user_uuid = @<ls_entity>-UserUuid INTO @DATA(ls_db_user).
      IF sy-subrc = 0.
        IF <ls_entity>-%control-FullName = if_abap_behv=>mk-on. ls_db_user-full_name = <ls_entity>-FullName. ENDIF.
        IF <ls_entity>-%control-Bio      = if_abap_behv=>mk-on. ls_db_user-bio       = <ls_entity>-Bio. ENDIF.
        GET TIME STAMP FIELD ls_db_user-last_changed_at.
        ls_db_user-last_changed_at_max = ls_db_user-last_changed_at.
        INSERT ls_db_user INTO TABLE lcl_buffer=>mt_buffer-user.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
    IF keys IS NOT INITIAL.
      SELECT * FROM zuser_057 FOR ALL ENTRIES IN @keys
        WHERE user_uuid = @keys-UserUuid INTO TABLE @DATA(lt_users).
      result = CORRESPONDING lcl_buffer=>tt_users_mapped( lt_users MAPPING TO ENTITY ).
    ENDIF.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_Posts.
    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<ls_key>).
      SELECT * FROM zpost_057 WHERE author_uuid = @<ls_key>-UserUuid INTO TABLE @DATA(lt_posts).
      IF result_requested = abap_true.
        APPEND LINES OF CORRESPONDING lcl_buffer=>tt_posts_mapped( lt_posts MAPPING TO ENTITY ) TO result.
      ENDIF.
      LOOP AT lt_posts ASSIGNING FIELD-SYMBOL(<ls_post>).
        INSERT VALUE #( source-%key = <ls_key>-%key
                        target-%key = VALUE #( PostUuid = <ls_post>-post_uuid ) )
               INTO TABLE association_links.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD cba_Posts.
    LOOP AT entities_cba ASSIGNING FIELD-SYMBOL(<ls_parent>).
      LOOP AT <ls_parent>-%target ASSIGNING FIELD-SYMBOL(<ls_post_create>).
        DATA(ls_post) = CORRESPONDING zpost_057( <ls_post_create> MAPPING FROM ENTITY ).
        ls_post-author_uuid = <ls_parent>-UserUuid.
        GET TIME STAMP FIELD ls_post-created_at.
        ls_post-local_last_changed_at = ls_post-created_at.
        INSERT ls_post INTO TABLE lcl_buffer=>mt_buffer-posts.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

" 3. Post (Child) Behavior Implementation
CLASS lhc_Post DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Post.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Post.
    METHODS read   FOR READ   IMPORTING keys FOR READ Post RESULT result.
    METHODS rba_User FOR READ IMPORTING keys_rba FOR READ Post\_User FULL result_requested RESULT result LINK association_links.
ENDCLASS.

CLASS lhc_Post IMPLEMENTATION.
  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      SELECT SINGLE * FROM zpost_057 WHERE post_uuid = @<ls_entity>-PostUuid INTO @DATA(ls_db_post).
      IF sy-subrc = 0.
        IF <ls_entity>-%control-ContentText = if_abap_behv=>mk-on. ls_db_post-content_text = <ls_entity>-ContentText. ENDIF.
        GET TIME STAMP FIELD ls_db_post-local_last_changed_at.
        INSERT ls_db_post INTO TABLE lcl_buffer=>mt_buffer-posts.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
    IF keys IS NOT INITIAL.
      SELECT * FROM zpost_057 FOR ALL ENTRIES IN @keys
        WHERE post_uuid = @keys-PostUuid INTO TABLE @DATA(lt_posts).
      result = CORRESPONDING #( lt_posts MAPPING TO ENTITY ).
    ENDIF.
  ENDMETHOD.

  METHOD rba_User.
    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<ls_key>).
      SELECT SINGLE author_uuid FROM zpost_057 WHERE post_uuid = @<ls_key>-PostUuid INTO @DATA(lv_author).
      SELECT SINGLE * FROM zuser_057 WHERE user_uuid = @lv_author INTO @DATA(ls_user).
      IF result_requested = abap_true.
        INSERT CORRESPONDING #( ls_user MAPPING TO ENTITY ) INTO TABLE result.
      ENDIF.
      INSERT VALUE #( source-%key = <ls_key>-%key target-%key = VALUE #( UserUuid = ls_user-user_uuid ) )
             INTO TABLE association_links.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

" 4. Saver Class Implementation
CLASS lsc_ZI_USER_057 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZI_USER_057 IMPLEMENTATION.
  METHOD finalize.          ENDMETHOD.
  METHOD check_before_save. ENDMETHOD.

  METHOD save.
    " Final persistence to Database
    IF lcl_buffer=>mt_buffer-user IS NOT INITIAL.
      MODIFY zuser_057 FROM TABLE @lcl_buffer=>mt_buffer-user.
    ENDIF.
    IF lcl_buffer=>mt_buffer-posts IS NOT INITIAL.
      MODIFY zpost_057 FROM TABLE @lcl_buffer=>mt_buffer-posts.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    CLEAR lcl_buffer=>mt_buffer.
  ENDMETHOD.

  METHOD cleanup_finalize.  ENDMETHOD.
ENDCLASS.
