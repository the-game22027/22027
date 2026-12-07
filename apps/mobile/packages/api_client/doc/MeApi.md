# api_client.api.MeApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**meControllerChangePasswordV1**](MeApi.md#mecontrollerchangepasswordv1) | **POST** /v1/me/password | Ends every session and returns a fresh one for this device, so the caller stays signed in.
[**meControllerDeleteAvatarV1**](MeApi.md#mecontrollerdeleteavatarv1) | **DELETE** /v1/me/avatar | Clears the profile photo and deletes any managed storage object (ADR-0041).
[**meControllerDeleteMeV1**](MeApi.md#mecontrollerdeletemev1) | **DELETE** /v1/me | 
[**meControllerGetMeV1**](MeApi.md#mecontrollergetmev1) | **GET** /v1/me | 
[**meControllerUpdateMeV1**](MeApi.md#mecontrollerupdatemev1) | **PATCH** /v1/me | 
[**meControllerUploadAvatarV1**](MeApi.md#mecontrolleruploadavatarv1) | **PUT** /v1/me/avatar | Uploads a new profile photo (ADR-0041): validated, EXIF-stripped, and cropped to 256×256 WebP.


# **meControllerChangePasswordV1**
> AuthTokensDto meControllerChangePasswordV1(changePasswordDto)

Ends every session and returns a fresh one for this device, so the caller stays signed in.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();
final ChangePasswordDto changePasswordDto = ; // ChangePasswordDto | 

try {
    final response = api.meControllerChangePasswordV1(changePasswordDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerChangePasswordV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changePasswordDto** | [**ChangePasswordDto**](ChangePasswordDto.md)|  | 

### Return type

[**AuthTokensDto**](AuthTokensDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **meControllerDeleteAvatarV1**
> MeDto meControllerDeleteAvatarV1()

Clears the profile photo and deletes any managed storage object (ADR-0041).

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();

try {
    final response = api.meControllerDeleteAvatarV1();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerDeleteAvatarV1: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MeDto**](MeDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **meControllerDeleteMeV1**
> meControllerDeleteMeV1()



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();

try {
    api.meControllerDeleteMeV1();
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerDeleteMeV1: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **meControllerGetMeV1**
> MeDto meControllerGetMeV1()



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();

try {
    final response = api.meControllerGetMeV1();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerGetMeV1: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MeDto**](MeDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **meControllerUpdateMeV1**
> MeDto meControllerUpdateMeV1(updateMeDto)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();
final UpdateMeDto updateMeDto = ; // UpdateMeDto | 

try {
    final response = api.meControllerUpdateMeV1(updateMeDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerUpdateMeV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **updateMeDto** | [**UpdateMeDto**](UpdateMeDto.md)|  | 

### Return type

[**MeDto**](MeDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **meControllerUploadAvatarV1**
> MeDto meControllerUploadAvatarV1(file)

Uploads a new profile photo (ADR-0041): validated, EXIF-stripped, and cropped to 256×256 WebP.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMeApi();
final MultipartFile file = BINARY_DATA_HERE; // MultipartFile | 

try {
    final response = api.meControllerUploadAvatarV1(file);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MeApi->meControllerUploadAvatarV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **file** | **MultipartFile**|  | 

### Return type

[**MeDto**](MeDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

