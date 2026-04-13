@EndUserText.label: 'Posts Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true

define view entity ZC_POST_057
  as projection on ZI_POST_057
{
  key PostUuid,
      AuthorUuid,
      @Search.defaultSearchElement: true
      ContentText,
      MediaType,
      MediaUrl,
      LocationName,
      LikesCount,
      CommentsCount,
      Visibility,
      CreatedAt,
      LocalLastChangedAt,
      
      /* Associations */
      _User : redirected to parent ZC_USER_057
}
