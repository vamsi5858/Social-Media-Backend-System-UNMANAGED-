@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Social Media Posts'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_POST_057
  as select from zpost_057
  association to parent ZI_USER_057 as _User on $projection.AuthorUuid = _User.UserUuid
{
  key post_uuid             as PostUuid,
      author_uuid           as AuthorUuid,
      content_text          as ContentText,
      media_url             as MediaUrl,
      media_type            as MediaType,
      location_name         as LocationName,
      likes_count           as LikesCount,
      comments_count        as CommentsCount,
      visibility            as Visibility,
      
      /* Administrative Fields */
      created_at            as CreatedAt,
      created_by            as CreatedBy,
      local_last_changed_at as LocalLastChangedAt,

      /* Association */
      _User
}
