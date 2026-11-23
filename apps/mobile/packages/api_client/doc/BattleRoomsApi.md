# api_client.api.BattleRoomsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**roomsControllerCloseV1**](BattleRoomsApi.md#roomscontrollerclosev1) | **DELETE** /v1/battle-rooms/{roomId} | Host only, in the lobby.
[**roomsControllerCreateV1**](BattleRoomsApi.md#roomscontrollercreatev1) | **POST** /v1/battle-rooms | The caller is the host; share the &#x60;code&#x60; with friends.
[**roomsControllerGetV1**](BattleRoomsApi.md#roomscontrollergetv1) | **GET** /v1/battle-rooms/{roomId} | 
[**roomsControllerJoinV1**](BattleRoomsApi.md#roomscontrollerjoinv1) | **POST** /v1/battle-rooms/join | 200 also when already a member. A block with any member answers ROOM_NOT_FOUND, like a wrong code.
[**roomsControllerLeaveV1**](BattleRoomsApi.md#roomscontrollerleavev1) | **DELETE** /v1/battle-rooms/{roomId}/members/{userId} | Leave (your own id), or the host removes a member in the lobby. The host leaving passes the host on.
[**roomsControllerStartV1**](BattleRoomsApi.md#roomscontrollerstartv1) | **POST** /v1/battle-rooms/{roomId}/start | Host only: a battle with every member; the game itself arrives on the socket as &#x60;battle:found&#x60;.
[**roomsControllerUpdateV1**](BattleRoomsApi.md#roomscontrollerupdatev1) | **PATCH** /v1/battle-rooms/{roomId} | Host only, in the lobby.


# **roomsControllerCloseV1**
> roomsControllerCloseV1(roomId)

Host only, in the lobby.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final String roomId = roomId_example; // String | 

try {
    api.roomsControllerCloseV1(roomId);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerCloseV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerCreateV1**
> BattleRoomDto roomsControllerCreateV1(createBattleRoomDto)

The caller is the host; share the `code` with friends.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final CreateBattleRoomDto createBattleRoomDto = ; // CreateBattleRoomDto | 

try {
    final response = api.roomsControllerCreateV1(createBattleRoomDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerCreateV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createBattleRoomDto** | [**CreateBattleRoomDto**](CreateBattleRoomDto.md)|  | 

### Return type

[**BattleRoomDto**](BattleRoomDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerGetV1**
> BattleRoomDto roomsControllerGetV1(roomId)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final String roomId = roomId_example; // String | 

try {
    final response = api.roomsControllerGetV1(roomId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerGetV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 

### Return type

[**BattleRoomDto**](BattleRoomDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerJoinV1**
> BattleRoomDto roomsControllerJoinV1(joinBattleRoomDto)

200 also when already a member. A block with any member answers ROOM_NOT_FOUND, like a wrong code.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final JoinBattleRoomDto joinBattleRoomDto = ; // JoinBattleRoomDto | 

try {
    final response = api.roomsControllerJoinV1(joinBattleRoomDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerJoinV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **joinBattleRoomDto** | [**JoinBattleRoomDto**](JoinBattleRoomDto.md)|  | 

### Return type

[**BattleRoomDto**](BattleRoomDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerLeaveV1**
> roomsControllerLeaveV1(roomId, userId)

Leave (your own id), or the host removes a member in the lobby. The host leaving passes the host on.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final String roomId = roomId_example; // String | 
final String userId = userId_example; // String | 

try {
    api.roomsControllerLeaveV1(roomId, userId);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerLeaveV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **userId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerStartV1**
> RoomBattleStartedDto roomsControllerStartV1(roomId)

Host only: a battle with every member; the game itself arrives on the socket as `battle:found`.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final String roomId = roomId_example; // String | 

try {
    final response = api.roomsControllerStartV1(roomId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerStartV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 

### Return type

[**RoomBattleStartedDto**](RoomBattleStartedDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **roomsControllerUpdateV1**
> BattleRoomDto roomsControllerUpdateV1(roomId, updateBattleRoomDto)

Host only, in the lobby.

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getBattleRoomsApi();
final String roomId = roomId_example; // String | 
final UpdateBattleRoomDto updateBattleRoomDto = ; // UpdateBattleRoomDto | 

try {
    final response = api.roomsControllerUpdateV1(roomId, updateBattleRoomDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BattleRoomsApi->roomsControllerUpdateV1: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **updateBattleRoomDto** | [**UpdateBattleRoomDto**](UpdateBattleRoomDto.md)|  | 

### Return type

[**BattleRoomDto**](BattleRoomDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

