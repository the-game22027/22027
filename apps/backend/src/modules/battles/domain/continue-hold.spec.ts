import { findContinueReleaseAt, markReadyToContinue, openContinueHold } from './continue-hold';

const at = (ms: number) => new Date(Date.UTC(2026, 11, 8, 12) + ms);

describe('the pause between rounds (08 §2.5)', () => {
  it('opens with the bots ready, a minimum pause and a deadline', () => {
    const hold = openContinueHold(3, ['BOT'], at(0), 3_000, 60_000);
    expect(hold).toEqual({ nextRoundNo: 3, earliestAt: at(3_000), deadlineAt: at(60_000), readyIds: ['BOT'] });
  });

  it('waits for every player still in, and counts a second «نكمل» once', () => {
    let hold = openContinueHold(2, [], at(0), 3_000, 60_000);
    hold = markReadyToContinue(hold, 'P1');
    expect(findContinueReleaseAt(hold, ['P1', 'P2'], at(5_000))).toBeNull();
    expect(markReadyToContinue(hold, 'P1').readyIds).toEqual(['P1']);
    hold = markReadyToContinue(hold, 'P2');
    expect(findContinueReleaseAt(hold, ['P1', 'P2'], at(5_000))).toEqual(at(5_000));
  });

  it('never starts before the minimum pause, so a reveal keeps its time', () => {
    let hold = openContinueHold(2, [], at(0), 3_000, 60_000);
    hold = markReadyToContinue(markReadyToContinue(hold, 'P1'), 'P2');
    expect(findContinueReleaseAt(hold, ['P1', 'P2'], at(1_000))).toEqual(at(3_000));
  });

  it('does not wait for a player who left', () => {
    const hold = markReadyToContinue(openContinueHold(2, [], at(0), 3_000, 60_000), 'P1');
    expect(findContinueReleaseAt(hold, ['P1'], at(4_000))).toEqual(at(4_000));
  });

  it('keeps the deadline after the minimum pause when the timeout is shorter', () => {
    expect(openContinueHold(2, [], at(0), 9_000, 5_000).deadlineAt).toEqual(at(9_000));
  });
});
