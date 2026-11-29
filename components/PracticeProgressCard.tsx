import React from 'react';

interface PracticeProgressCardProps {
  totalSessions: number;
  totalReps: number;
  currentStreak: number;
  longestStreak: number;
  repsThisWeek: number;
}

const PracticeProgressCard: React.FC<PracticeProgressCardProps> = ({
  totalSessions,
  totalReps,
  currentStreak,
  longestStreak,
  repsThisWeek,
}) => (
  <section className="settings-card w-full max-w-md" aria-label="Practice progress">
    <p className="settings-group-label">Progress</p>
    <p className="mt-1 text-sm text-gray-300">
      {totalSessions} session{totalSessions === 1 ? '' : 's'} · {totalReps.toLocaleString()} reps
    </p>
    <div className="mt-3 grid grid-cols-3 gap-2">
      <div className="rounded-xl bg-gray-950/50 px-2 py-2.5 text-center ring-1 ring-gray-700/40">
        <p className="text-lg font-semibold text-cyan-300">{currentStreak}</p>
        <p className="label-meta">Day streak</p>
      </div>
      <div className="rounded-xl bg-gray-950/50 px-2 py-2.5 text-center ring-1 ring-gray-700/40">
        <p className="text-lg font-semibold text-white">{longestStreak}</p>
        <p className="label-meta">Best streak</p>
      </div>
      <div className="rounded-xl bg-gray-950/50 px-2 py-2.5 text-center ring-1 ring-gray-700/40">
        <p className="text-lg font-semibold text-white">{repsThisWeek.toLocaleString()}</p>
        <p className="label-meta">Reps (7d)</p>
      </div>
    </div>
  </section>
);

export default PracticeProgressCard;