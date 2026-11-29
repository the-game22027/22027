# api_client.model.AuthTokensDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accessToken** | **String** |  | 
**accessTokenExpiresAt** | **String** |  | 
**isNewUser** | **bool** |  | 
**knownDeviceToken** | **String** | Only from the password routes, and only when the device had no valid one: store it and send it on the next login. | [optional] 
**refreshToken** | **String** |  | 
**user** | [**MeDto**](MeDto.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


