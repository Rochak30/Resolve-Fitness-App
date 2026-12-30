// Generates test_data/running_programs.json with realistic, gradually
// progressing running schedules. Run with: node generate_seed.js
const fs = require('fs');
const path = require('path');

function restDay(dayOfWeek, title = 'Rest day', details = 'Rest, hydrate and let your legs absorb the training.') {
  return { dayOfWeek, type: 'rest', title, details };
}

function easyRun(dayOfWeek, distanceKm, durationMinutes, options = {}) {
  return {
    dayOfWeek,
    type: 'run',
    title: options.title || 'Easy run',
    details: options.details || 'Conversational pace — you should be able to speak in full sentences. Keep it relaxed and finish with 4 x 20s relaxed strides.',
    distanceKm,
    durationMinutes,
  };
}

function intervals(dayOfWeek, title, details, distanceKm, durationMinutes) {
  return { dayOfWeek, type: 'intervals', title, details, distanceKm, durationMinutes };
}

function tempo(dayOfWeek, title, details, distanceKm, durationMinutes) {
  return { dayOfWeek, type: 'tempo', title, details, distanceKm, durationMinutes };
}

function longRun(dayOfWeek, distanceKm, durationMinutes, options = {}) {
  return {
    dayOfWeek,
    type: 'longRun',
    title: options.title || 'Long run',
    details: options.details || 'Steady, comfortable effort. Start slower than you think you need to and finish strong. Practise drinking and fuelling on the run.',
    distanceKm,
    durationMinutes,
  };
}

function raceDay(dayOfWeek, title, details, distanceKm, durationMinutes) {
  return { dayOfWeek, type: 'longRun', title, details, distanceKm, durationMinutes };
}

function walkRun(dayOfWeek, title, details, durationMinutes, distanceKm) {
  const day = { dayOfWeek, type: 'walkRun', title, details, durationMinutes };
  if (distanceKm) day.distanceKm = distanceKm;
  return day;
}

function buildWeek(week, focus, sessions, options = {}) {
  const restTitle = options.restTitle || 'Rest day';
  const restDetails = options.restDetails;
  const days = [];
  for (let d = 1; d <= 7; d++) {
    if (sessions[d]) {
      days.push(sessions[d]);
    } else {
      days.push(restDay(d, restTitle, restDetails));
    }
  }
  return { week, focus, days };
}

function buildProgram({ id, title, subtitle, description, level, distanceLabel, sortOrder, daysPerWeek, weeks, restOptions }) {
  for (const w of weeks) {
    const trainingDays = w.days.filter((d) => d.type !== 'rest').length;
    if (trainingDays !== daysPerWeek) {
      throw new Error(`${id} week ${w.week} has ${trainingDays} training days, expected ${daysPerWeek}`);
    }
  }
  return {
    id,
    map: {
      title,
      subtitle,
      description,
      level,
      weeks: weeks.length,
      daysPerWeek,
      distanceLabel,
      sortOrder,
      schedule: weeks,
    },
  };
}

// ---------------------------------------------------------------------------
// Couch to 5K — 9 weeks, 3 days a week, beginner
// ---------------------------------------------------------------------------
const couchWeeks = [
  [1, 'Start moving', 28, 'Brisk 5 min walk to warm up, then 6 rounds of 1 min jog + 2 min walk. Cool down 5 min walk.'],
  [2, 'Longer jog intervals', 31, 'Warm up 5 min walk, then 7 rounds of 1 min jog + 2 min walk. Cool down 5 min walk.'],
  [3, 'Bigger jog blocks', 31, 'Warm up 5 min walk, then 6 rounds of 90s jog + 2 min walk. Cool down 5 min walk.'],
  [4, 'Three-minute efforts', 35, 'Warm up 5 min walk, then 5 rounds of 3 min jog + 2 min walk. Cool down 5 min walk.'],
  [5, 'Five-minute efforts', 34, 'Warm up 5 min walk, then 3 rounds of 5 min jog + 3 min walk. Cool down 5 min walk.'],
  [6, 'Longer blocks', 34, 'Warm up 5 min walk, then 2 rounds of 10 min jog + 2 min walk. Cool down 5 min walk.'],
  [7, 'Continuous running', 25, 'Warm up 5 min walk, then run 25 minutes at an easy, conversational pace. Cool down 5 min walk.'],
  [8, 'Almost there', 28, 'Warm up 5 min walk, then run 28 minutes at an easy, conversational pace. Cool down 5 min walk.'],
  [9, '5K continuous run', 30, 'Warm up 5 min walk, then run 30 minutes (about 5 km) at an easy pace. Cool down 5 min walk.'],
];
const couchTitles = [
  'Run/walk intervals',
  'Run/walk intervals',
  'Run/walk intervals',
  'Run/walk intervals',
  'Run/walk intervals',
  'Run/walk blocks',
  'Continuous run',
  'Continuous run',
  '5K continuous run',
];
const couchSessions = [[1], [3], [5]];
const couchTo5K = buildProgram({
  id: 'run_c25k',
  title: 'Couch to 5K',
  subtitle: 'From your first jog to 30 minutes non-stop.',
  description: 'A gentle nine-week plan that alternates walking and jogging, then builds to a continuous 30-minute run. Three sessions a week with plenty of recovery days.',
  level: 'beginner',
  distanceLabel: '5K',
  sortOrder: 1,
  daysPerWeek: 3,
  restOptions: { restTitle: 'Rest or easy walk', restDetails: 'Rest and recover, or take a relaxed 20-30 minute walk if you feel good.' },
  weeks: couchWeeks.map(([week, focus, duration, details], index) => {
    const type = week <= 6 ? 'walkRun' : 'run';
    const title = couchTitles[index];
    const distance = week === 9 ? 5 : undefined;
    const day = (d) => walkRun(d, title, details, duration, distance);
    if (week === 7 || week === 8 || week === 9) {
      const maker = (d) => ({
        dayOfWeek: d,
        type: 'run',
        title,
        details,
        durationMinutes: duration,
        ...(distance ? { distanceKm: distance } : {}),
      });
      return buildWeek(week, focus, {
        1: maker(1), 3: maker(3), 5: maker(5),
      }, { restTitle: 'Rest or easy walk', restDetails: 'Rest and recover, or take a relaxed 20-30 minute walk if you feel good.' });
    }
    return buildWeek(week, focus, {
      1: day(1), 3: day(3), 5: day(5),
    }, { restTitle: 'Rest or easy walk', restDetails: 'Rest and recover, or take a relaxed 20-30 minute walk if you feel good.' });
  }),
});

// ---------------------------------------------------------------------------
// 5K Builder — 6 weeks, 3 days a week, beginner
// ---------------------------------------------------------------------------
const fiveK = buildProgram({
  id: 'run_5k',
  title: '5K Builder',
  subtitle: 'Turn a 20-minute jog into a confident 5K.',
  description: 'Six weeks of intervals, easy runs and a weekend long run that finish with a 5K race-day effort. Ideal once you can run 20 minutes without stopping.',
  level: 'beginner',
  distanceLabel: '5K',
  sortOrder: 2,
  daysPerWeek: 3,
  weeks: [
    buildWeek(1, 'Find your pace', {
      1: intervals(1, 'Track intervals', 'Warm up 10 min easy, then 6 x 400m at a controlled hard effort with 200m easy jog recovery. Cool down 5 min.', 3.0, 30),
      3: easyRun(3, 3.0, 22, { details: 'Easy conversational run. Focus on relaxed shoulders and quick, light steps.' }),
      6: longRun(6, 4.0, 30),
    }),
    buildWeek(2, 'Add a little distance', {
      1: intervals(1, 'Track intervals', 'Warm up 10 min easy, then 8 x 400m with 200m easy jog recovery. Cool down 5 min.', 4.0, 36),
      3: easyRun(3, 3.5, 25),
      6: longRun(6, 5.0, 37),
    }),
    buildWeek(3, 'Build endurance', {
      1: intervals(1, '800m repeats', 'Warm up 10 min easy, then 5 x 800m at 5K effort with 2 min easy jog between. Cool down 5 min.', 4.5, 38),
      3: easyRun(3, 3.5, 25),
      6: longRun(6, 5.5, 40),
    }),
    buildWeek(4, 'Recovery week', {
      1: intervals(1, 'Relaxed intervals', 'Warm up 10 min easy, then 6 x 400m at a steady effort with 200m walk-jog recovery. Cool down 5 min.', 3.0, 30),
      3: easyRun(3, 3.0, 22, { details: 'Very easy recovery run. Keep your breathing comfortable the whole way.' }),
      6: longRun(6, 4.5, 33, { title: 'Relaxed long run', details: 'Comfortable distance at an easy pace — no need to push today.' }),
    }),
    buildWeek(5, 'Peak week', {
      1: intervals(1, 'Kilometre repeats', 'Warm up 10 min easy, then 4 x 1 km at 5K effort with 2 min jog recovery. Cool down 5 min.', 4.5, 40),
      3: easyRun(3, 4.0, 28),
      6: longRun(6, 7.0, 50, { title: 'Longest run', details: 'Your longest run of the plan. Stay relaxed, take water and keep the effort easy.' }),
    }),
    buildWeek(6, 'Taper and race', {
      1: intervals(1, 'Sharpener intervals', 'Warm up 10 min easy, then 4 x 400m at 5K effort with 200m easy jog recovery. Cool down 5 min.', 2.5, 25),
      3: easyRun(3, 2.0, 15, { title: 'Shakeout jog', details: 'Very short easy jog to keep the legs fresh. Finish with 4 x 20s strides.' }),
      6: raceDay(6, '5K race day', 'Warm up 10-15 min easy with a few strides. Run 5K at a controlled hard effort you can hold to the finish.', 5.0, 32),
    }),
  ],
});

// ---------------------------------------------------------------------------
// 10K Build — 8 weeks, 4 days a week, intermediate
// ---------------------------------------------------------------------------
function tenKWeek(week, focus, ia, easy, t, long) {
  return buildWeek(week, focus, {
    1: intervals(1, ia[0], ia[1], ia[2], ia[3]),
    2: easyRun(2, easy[0], easy[1]),
    4: tempo(4, t[0], t[1], t[2], t[3]),
    6: longRun(6, long[0], long[1], long[2] ? { title: long[2], details: long[3] } : {}),
  });
}
const tenK = buildProgram({
  id: 'run_10k',
  title: '10K Build',
  subtitle: 'Four runs a week to your first fast 10K.',
  description: 'Eight weeks mixing intervals, tempo work and a progressive long run. Cutback weeks keep you fresh before a taper into race day.',
  level: 'intermediate',
  distanceLabel: '10K',
  sortOrder: 3,
  daysPerWeek: 4,
  weeks: [
    tenKWeek(1, 'Settle into the rhythm',
      ['Track intervals', 'Warm up 10 min easy, then 5 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.0, 40],
      [4.0, 28],
      ['Tempo run', 'Warm up 10 min easy, then 2 km at a comfortably hard tempo pace. Cool down 10 min easy.', 4.0, 26],
      [6.0, 42]),
    tenKWeek(2, 'Stronger efforts',
      ['Track intervals', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 44],
      [4.5, 32],
      ['Tempo run', 'Warm up 10 min easy, then 3 km at tempo pace. Cool down 10 min easy.', 5.0, 30],
      [7.0, 48]),
    tenKWeek(3, 'Build the engine',
      ['Kilometre repeats', 'Warm up 10 min easy, then 4 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 45],
      [5.0, 35],
      ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 5.5, 33],
      [8.0, 55]),
    tenKWeek(4, 'Recovery week',
      ['Relaxed intervals', 'Warm up 10 min easy, then 5 x 400m at a steady effort with 200m easy jog recovery. Cool down 5 min.', 3.5, 30],
      [4.0, 28],
      ['Easy tempo', 'Warm up 10 min easy, then 2 km at a comfortable tempo effort. Cool down 10 min easy.', 4.0, 26],
      [6.0, 42, 'Relaxed long run', 'Keep the effort easy and enjoy the shorter distance this week.']),
    tenKWeek(5, 'Push the pace',
      ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.5, 50],
      [5.0, 35],
      ['Tempo run', 'Warm up 10 min easy, then 4.5 km at tempo pace. Cool down 10 min easy.', 6.0, 36],
      [9.0, 60]),
    tenKWeek(6, 'Go longer',
      ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 45],
      [5.5, 38],
      ['Tempo run', 'Warm up 10 min easy, then 5 km at tempo pace. Cool down 10 min easy.', 6.5, 38],
      [10.0, 66]),
    tenKWeek(7, 'Peak week',
      ['Cruise intervals', 'Warm up 10 min easy, then 4 x 1 km at a controlled hard effort with 2 min easy jog recovery. Cool down 5 min.', 5.0, 42],
      [5.5, 38],
      ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 6.0, 35],
      [10.0, 65, 'Peak long run', 'Your last big run before race week. Keep it smooth and finish with energy in the tank.']),
    buildWeek(8, 'Taper and race', {
      1: easyRun(1, 3.0, 20, { title: 'Easy taper run', details: 'Short and relaxed. Keep the legs turning over without any strain.' }),
      2: intervals(2, 'Race-week strides', 'Warm up 10 min easy, then 4 x 400m at 10K effort with 200m easy jog recovery. Cool down 5 min.', 2.5, 25),
      4: easyRun(4, 2.0, 15, { title: 'Shakeout jog', details: 'Easy shakeout with 4 x 20s strides to stay sharp.' }),
      6: raceDay(6, '10K race day', 'Warm up 10-15 min easy with a few strides. Run 10K at an even, controlled hard effort and finish strong.', 10.0, 55),
    }),
  ],
});

// ---------------------------------------------------------------------------
// Half Marathon — 12 weeks, 5 days a week, advanced
// ---------------------------------------------------------------------------
function halfWeek(week, focus, run, int, temp, easy2, long) {
  return buildWeek(week, focus, {
    1: easyRun(1, run[0], run[1]),
    2: intervals(2, int[0], int[1], int[2], int[3]),
    4: tempo(4, temp[0], temp[1], temp[2], temp[3]),
    5: easyRun(5, easy2[0], easy2[1]),
    6: longRun(6, long[0], long[1], long[2] ? { title: long[2], details: long[3] } : {}),
  });
}
const halfWeeks = [
  halfWeek(1, 'Base building',
    [5.0, 32],
    ['Track intervals', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 44],
    ['Tempo run', 'Warm up 10 min easy, then 3 km at tempo pace. Cool down 10 min easy.', 5.0, 30],
    [4.0, 26],
    [8.0, 52]),
  halfWeek(2, 'Find your rhythm',
    [5.0, 32],
    ['Kilometre repeats', 'Warm up 10 min easy, then 4 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 44],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 6.0, 35],
    [5.0, 32],
    [10.0, 64]),
  halfWeek(3, 'Longer efforts',
    [6.0, 38],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 7.0, 40],
    [5.0, 32],
    [12.0, 75]),
  halfWeek(4, 'Recovery week',
    [4.0, 26],
    ['Relaxed intervals', 'Warm up 10 min easy, then 5 x 400m at a steady effort with 200m easy jog recovery. Cool down 5 min.', 3.5, 30],
    ['Easy tempo', 'Warm up 10 min easy, then 3 km at a comfortable tempo effort. Cool down 10 min easy.', 5.0, 30],
    [4.0, 26],
    [8.0, 52, 'Relaxed long run', 'Shorter and easy — let the body adapt to the first block of training.']),
  halfWeek(5, 'Back to work',
    [6.0, 38],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 44],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 7.0, 40],
    [5.0, 32],
    [12.0, 75]),
  halfWeek(6, 'Strength block',
    [6.0, 38],
    ['1200m repeats', 'Warm up 10 min easy, then 4 x 1200m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.5, 50],
    ['Tempo run', 'Warm up 10 min easy, then 5 km at tempo pace. Cool down 10 min easy.', 8.0, 44],
    [6.0, 38],
    [14.0, 86]),
  halfWeek(7, 'Climb the mileage',
    [7.0, 44],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    ['Tempo run', 'Warm up 10 min easy, then 5 km at tempo pace. Cool down 10 min easy.', 8.0, 44],
    [6.0, 38],
    [16.0, 96]),
  halfWeek(8, 'Recovery week',
    [5.0, 32],
    ['Strides session', 'Warm up 10 min easy, then 6 x 400m relaxed with 200m walk recovery. Cool down 5 min.', 4.0, 34],
    ['Easy tempo', 'Warm up 10 min easy, then 3 km at a comfortable tempo effort. Cool down 10 min easy.', 6.0, 35],
    [4.0, 26],
    [10.0, 64, 'Relaxed long run', 'Keep it easy and smooth. Next week the mileage climbs again.']),
  halfWeek(9, 'Big weeks begin',
    [7.0, 44],
    ['1200m repeats', 'Warm up 10 min easy, then 4 x 1200m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.5, 50],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 9.0, 48],
    [6.0, 38],
    [16.0, 96]),
  halfWeek(10, 'Peak week',
    [7.0, 44],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 9.0, 48],
    [6.0, 38],
    [18.0, 110, 'Peak long run', 'Your longest run before the race. Practise race-day fuelling and stay controlled.']),
  halfWeek(11, 'Taper begins',
    [5.0, 32],
    ['Sharpener intervals', 'Warm up 10 min easy, then 5 x 400m at 10K effort with 200m easy jog recovery. Cool down 5 min.', 3.5, 30],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 6.0, 35],
    [4.0, 26],
    [12.0, 75, 'Taper long run', 'Shorter long run at an easy effort. Let the fitness settle in.']),
  buildWeek(12, 'Race week', {
    1: easyRun(1, 4.0, 26, { title: 'Easy taper run', details: 'Short, easy and relaxed. Resist the urge to run faster.' }),
    2: intervals(2, 'Race-week strides', 'Warm up 10 min easy, then 4 x 400m at 10K effort with 200m easy jog recovery. Cool down 5 min.', 2.5, 25),
    4: easyRun(4, 3.0, 20, { title: 'Shakeout jog', details: 'Easy shakeout with 4 x 20s strides to stay sharp.' }),
    5: easyRun(5, 2.0, 15, { title: 'Pre-race shakeout', details: 'Very short and relaxed. Keep the legs fresh for tomorrow.' }),
    6: raceDay(6, 'Half marathon race day', 'Warm up 10-15 min easy with a few strides. Run 21.1 km at a controlled, even effort and finish strong.', 21.1, 130),
  }),
];
const halfMarathon = buildProgram({
  id: 'run_half',
  title: 'Half Marathon',
  subtitle: 'Twelve weeks to 21.1 km with confidence.',
  description: 'Five runs a week combining intervals, tempo work, easy mileage and a progressive long run. Includes cutback weeks and a two-week taper into race day.',
  level: 'advanced',
  distanceLabel: '21.1K',
  sortOrder: 4,
  daysPerWeek: 5,
  weeks: halfWeeks,
});

// ---------------------------------------------------------------------------
// Marathon — 16 weeks, 6 days a week, advanced
// ---------------------------------------------------------------------------
function marathonWeek(week, focus, mon, tue, wed, thu, sat, long) {
  return buildWeek(week, focus, {
    1: easyRun(1, mon[0], mon[1]),
    2: intervals(2, tue[0], tue[1], tue[2], tue[3]),
    3: easyRun(3, wed[0], wed[1]),
    4: tempo(4, thu[0], thu[1], thu[2], thu[3]),
    6: easyRun(6, sat[0], sat[1], { title: 'Easy shakeout', details: 'Relaxed, short run to add easy mileage. Keep it conversational.' }),
    7: longRun(7, long[0], long[1], long[2] ? { title: long[2], details: long[3] } : {}),
  });
}
const marathonWeeks = [
  marathonWeek(1, 'Marathon base',
    [5.0, 32],
    ['800m repeats', 'Warm up 10 min easy, then 5 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 5.5, 44],
    [5.0, 32],
    ['Tempo run', 'Warm up 10 min easy, then 3 km at tempo pace. Cool down 10 min easy.', 6.0, 35],
    [4.0, 26],
    [12.0, 75]),
  marathonWeek(2, 'Build the base',
    [6.0, 38],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [6.0, 38],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 7.0, 40],
    [5.0, 32],
    [14.0, 86]),
  marathonWeek(3, 'Steady progress',
    [6.0, 38],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [7.0, 44],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 8.0, 44],
    [5.0, 32],
    [16.0, 96]),
  marathonWeek(4, 'Recovery week',
    [5.0, 32],
    ['Relaxed intervals', 'Warm up 10 min easy, then 5 x 400m at a steady effort with 200m easy jog recovery. Cool down 5 min.', 3.5, 30],
    [5.0, 32],
    ['Easy tempo', 'Warm up 10 min easy, then 3 km at a comfortable tempo effort. Cool down 10 min easy.', 6.0, 35],
    [4.0, 26],
    [12.0, 75, 'Relaxed long run', 'Shorter and easy. Absorb the first block of training and stay fresh.']),
  marathonWeek(5, 'Back to building',
    [7.0, 44],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [8.0, 50],
    ['Tempo run', 'Warm up 10 min easy, then 5 km at tempo pace. Cool down 10 min easy.', 9.0, 48],
    [6.0, 38],
    [18.0, 105]),
  marathonWeek(6, 'Longer and stronger',
    [7.0, 44],
    ['1200m repeats', 'Warm up 10 min easy, then 4 x 1200m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.5, 50],
    [8.0, 50],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 10.0, 52],
    [6.0, 38],
    [20.0, 115]),
  marathonWeek(7, 'Recovery week',
    [7.0, 44],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at a steady effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [9.0, 55],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 10.0, 52],
    [6.0, 38],
    [16.0, 96, 'Relaxed long run', 'Easy effort and shorter distance. Recovery is the goal this week.']),
  marathonWeek(8, 'Peak block begins',
    [8.0, 50],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [10.0, 60],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 11.0, 56],
    [7.0, 44],
    [22.0, 125]),
  marathonWeek(9, 'High mileage',
    [8.0, 50],
    ['1200m repeats', 'Warm up 10 min easy, then 4 x 1200m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.5, 50],
    [10.0, 60],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 12.0, 60],
    [7.0, 44],
    [24.0, 135]),
  marathonWeek(10, 'Recovery week',
    [6.0, 38],
    ['Strides session', 'Warm up 10 min easy, then 5 x 400m relaxed with 200m walk recovery. Cool down 5 min.', 4.0, 34],
    [7.0, 44],
    ['Easy tempo', 'Warm up 10 min easy, then 4 km at a comfortable tempo effort. Cool down 10 min easy.', 8.0, 44],
    [5.0, 32],
    [18.0, 105, 'Relaxed long run', 'Keep it easy and shorter than last week. The big weeks are coming.']),
  marathonWeek(11, 'Big push',
    [8.0, 50],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [10.0, 60],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 12.0, 60],
    [7.0, 44],
    [26.0, 145]),
  marathonWeek(12, 'Peak volume',
    [8.0, 50],
    ['Kilometre repeats', 'Warm up 10 min easy, then 5 x 1 km at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [10.0, 60],
    ['Tempo run', 'Warm up 10 min easy, then 6 km at tempo pace. Cool down 10 min easy.', 12.0, 60],
    [7.0, 44],
    [28.0, 155]),
  marathonWeek(13, 'Peak long run',
    [8.0, 50],
    ['800m repeats', 'Warm up 10 min easy, then 6 x 800m at 10K effort with 2 min easy jog recovery. Cool down 5 min.', 6.0, 48],
    [10.0, 60],
    ['Tempo run', 'Warm up 10 min easy, then 5 km at tempo pace. Cool down 10 min easy.', 10.0, 52],
    [7.0, 44],
    [32.0, 175, 'Peak 32 km long run', 'Your longest run of the plan. Practise race-day fuelling, pacing and gear at an easy effort.']),
  marathonWeek(14, 'Taper begins',
    [7.0, 44],
    ['Relaxed intervals', 'Warm up 10 min easy, then 5 x 400m at a steady effort with 200m easy jog recovery. Cool down 5 min.', 4.0, 34],
    [8.0, 50],
    ['Tempo run', 'Warm up 10 min easy, then 4 km at tempo pace. Cool down 10 min easy.', 9.0, 48],
    [6.0, 38],
    [20.0, 115, 'Taper long run', 'Shorter long run at an easy, controlled effort. Let the fitness settle in.']),
  marathonWeek(15, 'Taper and sharpen',
    [6.0, 38],
    ['Sharpener intervals', 'Warm up 10 min easy, then 4 x 400m at 10K effort with 200m easy jog recovery. Cool down 5 min.', 2.5, 25],
    [6.0, 38],
    ['Tempo run', 'Warm up 10 min easy, then 3 km at tempo pace. Cool down 10 min easy.', 7.0, 40],
    [5.0, 32],
    [12.0, 75, 'Taper long run', 'Last longer run before race day. Keep it comfortable and relaxed.']),
  buildWeek(16, 'Marathon race week', {
    1: easyRun(1, 4.0, 26, { title: 'Easy taper run', details: 'Very easy and relaxed. Resist the urge to add extra miles.' }),
    2: intervals(2, 'Race-week strides', 'Warm up 10 min easy, then 4 x 400m at 10K effort with 200m easy jog recovery. Cool down 5 min.', 2.5, 25),
    3: easyRun(3, 3.0, 20, { title: 'Easy shakeout', details: 'Short, easy shakeout. Focus on good form and rest.' }),
    4: easyRun(4, 3.0, 20, { title: 'Race-week shakeout', details: 'Short and easy with 4 x 20s strides to stay sharp.' }),
    6: easyRun(6, 3.0, 20, { title: 'Pre-race shakeout', details: 'Very short and relaxed the day before the marathon. Keep the legs fresh.' }),
    7: raceDay(7, 'Marathon race day', 'Warm up 10-15 min easy with a few strides. Run 42.2 km at a controlled, even effort. Start slower than goal pace and fuel early.', 42.2, 270),
  }),
];
const marathon = buildProgram({
  id: 'run_marathon',
  title: 'Marathon',
  subtitle: 'Sixteen weeks to 42.2 km.',
  description: 'Six runs a week with intervals, tempo, easy mileage and a long run that builds to 32 km before a three-week taper into race day. Built for runners with a solid half-marathon base.',
  level: 'advanced',
  distanceLabel: '42.2K',
  sortOrder: 5,
  daysPerWeek: 6,
  weeks: marathonWeeks,
});

const programs = [couchTo5K, fiveK, tenK, halfMarathon, marathon];
const output = {};
for (const program of programs) {
  output[program.id] = program.map;
}

const outPath = path.resolve(__dirname, '../../test_data/running_programs.json');
fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, JSON.stringify(output, null, 2) + '\n', 'utf8');
console.log(`Wrote ${programs.length} programs to ${outPath}`);
