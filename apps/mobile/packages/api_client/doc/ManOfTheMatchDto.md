# api_client.model.ManOfTheMatchDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**leaders** | [**List&lt;MotmPlayerDto&gt;**](MotmPlayerDto.md) | The top three by rating while the match is played. | 
**status** | **String** | ADR-0037: the pick waits for the lineups, is open until kickoff, then locked until the final ratings decide. | 
**winners** | [**List&lt;MotmPlayerDto&gt;**](MotmPlayerDto.md) | The highest rating at the end; several on a tie. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


