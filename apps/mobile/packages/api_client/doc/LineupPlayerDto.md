# api_client.model.LineupPlayerDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**grid** | [**LineupGridDto**](LineupGridDto.md) | Place on the pitch, keeper on row 1; null for the bench. | 
**name** | **String** |  | 
**playerId** | **String** |  | 
**position** | **String** | `GK`, `DF`, `MF`, `FW`, or null. | 
**rating** | **num** | The provider's match rating, 0-10; null before the player has one. | 
**shirtNumber** | **num** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


