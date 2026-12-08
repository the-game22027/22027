import { Body, Controller, Get, Param, ParseUUIDPipe, Put } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { type AuthContext, CurrentUser } from '@modules/auth';
import { PredictionQuery } from '../application/prediction.query';
import { PredictionsFacade } from '../application/predictions.facade';
import { PredictionDto, SubmitPredictionDto } from './dto/prediction.dto';
import { toPredictionDto } from './prediction-picks';

@ApiTags('predictions')
@ApiBearerAuth()
@Controller({ path: 'matches/:matchId/prediction', version: '1' })
export class PredictionsController {
  constructor(
    private readonly predictions: PredictionsFacade,
    private readonly query: PredictionQuery,
  ) {}

  @Put()
  async submit(
    @CurrentUser() auth: AuthContext,
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @Body() body: SubmitPredictionDto,
  ): Promise<PredictionDto> {
    return toPredictionDto(
      await this.predictions.submit({ userId: auth.userId, matchId }, body.picks, body.isDouble),
      false,
    );
  }

  @Get()
  async getOwn(
    @CurrentUser() auth: AuthContext,
    @Param('matchId', ParseUUIDPipe) matchId: string,
  ): Promise<PredictionDto> {
    const { prediction, locked } = await this.query.getOwn({ userId: auth.userId, matchId });
    return toPredictionDto(prediction, locked);
  }
}
