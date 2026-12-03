# api_client.model.MatchDetailDto

## Load the model package
```dart
import 'package:api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**awayTeam** | [**TeamDto**](TeamDto.md) |  | 
**competition** | [**MatchCompetitionDto**](MatchCompetitionDto.md) |  | 
**endedAt** | **String** |  | 
**homeTeam** | [**TeamDto**](TeamDto.md) |  | 
**id** | **String** |  | 
**kickoffAt** | **String** |  | 
**lineupsAvailable** | **bool** | Both lineups are stored: the lineup and the MOTM pick can be shown. | [optional] 
**minute** | **num** | The minute of play while the match is live. | [optional] 
**predictable** | **bool** |  | 
**roundLabel** | **String** |  | 
**score** | [**ScoreDto**](ScoreDto.md) |  | 
**serverTime** | **String** |  | 
**status** | **String** |  | 
**venue** | **String** | Stadium and city; null when the provider has none (09-match-details.md §7). | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


