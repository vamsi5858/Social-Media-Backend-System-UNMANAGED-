@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Social Media User Profile'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_USER_057
  as select from zuser_057
  composition [0..*] of ZI_POST_057 as _Posts
{
  key user_uuid           as UserUuid,
      username            as Username,
      full_name           as FullName,
      email               as Email,
      bio                 as Bio,
      profile_pic_url     as ProfilePicUrl,
      is_verified         as IsVerified,
      follower_count      as FollowerCount,
      account_status      as AccountStatus,
      
      /* Administrative Fields */
      created_at          as CreatedAt,
      created_by          as CreatedBy,
      last_changed_at     as LastChangedAt,
      last_changed_at_max as LastChangedAtMax,

      /* Composition */
      _Posts
}
