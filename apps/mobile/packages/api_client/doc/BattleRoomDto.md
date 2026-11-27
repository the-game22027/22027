# api_client.model.BattleRoomDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**code** | **String** |  | 
**createdAt** | **String** |  | 
**currentBattleId** | **String** |  | 
**difficultyLevel** | **String** |  | 
**expiresAt** | **String** |  | 
**gameType** | **String** | The first segment's game. | 
**host** | [**PublicUserDto**](PublicUserDto.md) |  | 
**id** | **String** |  | 
**inviteUrl** | **String** | The room link to share, `https://<links host>/r/<code>` (03 §3.6). | 
**maxPlayers** | **num** |  | 
**members** | [**List&lt;BattleRoomMemberDto&gt;**](BattleRoomMemberDto.md) |  | 
**segments** | [**List&lt;RoomSegmentDto&gt;**](RoomSegmentDto.md) | The games in order, each with the questions it plays (08 §19.4). | 
**status** | **String** |  | 
**topics** | **List&lt;String&gt;** | Empty = General. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


