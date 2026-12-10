# api_client.model.PredictionDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**isDouble** | **bool** | The week's double sits on this prediction (DEC-104). | 
**locked** | **bool** |  | 
**matchId** | **String** |  | 
**picks** | [**List&lt;PredictionPickDto&gt;**](PredictionPickDto.md) |  | 
**revision** | **num** |  | 
**score** | [**PredictionScoreBreakdownDto**](PredictionScoreBreakdownDto.md) | null until the match is scored after the final whistle (03 §1.7). Optional, so clients built against an older backend still read it. | [optional] 
**status** | **String** |  | 
**updatedAt** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


