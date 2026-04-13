@EndUserText.label: 'User Profile Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZC_USER_057
  provider contract transactional_query
  as projection on ZI_USER_057
{
  key UserUuid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      Username,
      FullName,
      Email,
      Bio,
      ProfilePicUrl,
      IsVerified,
      FollowerCount,
      AccountStatus,
      CreatedAt,
      LastChangedAt,
      LastChangedAtMax,
      
      /* Associations */
      _Posts : redirected to composition child ZC_POST_057
}
