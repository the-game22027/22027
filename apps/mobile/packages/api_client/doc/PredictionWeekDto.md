# api_client.model.PredictionWeekDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**days** | [**List&lt;PredictionWeekDayDto&gt;**](PredictionWeekDayDto.md) | Every day from `weekStartsOn` to `lastDay`, empty days included; matches in kickoff order. | 
**doubleMatchId** | **String** | The match holding the double of the week that holds today. | 
**lastDay** | **String** | Tomorrow: nothing after it is shown or predictable. | 
**serverTime** | **String** |  | 
**timezone** | **String** |  | 
**today** | **String** |  | 
**weekStartsOn** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


