# api_client.model.UpdateBattleRoomDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**difficultyLevel** | **String** |  | [optional] 
**gameType** | **String** | A one-game list; `segments` wins when both are sent. | [optional] 
**segments** | [**List&lt;RoomSegmentChoiceDto&gt;**](RoomSegmentChoiceDto.md) | The games in order, up to `rooms.segments.maxSegments` (`400 INVALID_SEGMENTS` past the limits). | [optional] 
**topics** | **List&lt;String&gt;** | Topic slugs from `GET /v1/battle-topics`; a round plays when it has any of them (08 §8.1). `[]` = General. Up to `rooms.maxTopics`, none twice (`400 INVALID_TOPICS`, also for an unknown slug). | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


