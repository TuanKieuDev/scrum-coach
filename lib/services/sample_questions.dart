import '../models/question.dart';

class SampleQuestions {
  static final List<Question> list = [
    // --- SCRUM THEORY & VALUES ---
    Question(
      id: 'q1',
      question:
          'Scrum is founded on empiricism and lean thinking. What are the three pillars of empiricism in Scrum?',
      options: [
        'Planning, Execution, and Inspection',
        'Transparency, Inspection, and Adaptation',
        'Respect, Openness, and Commitment',
        'Self-management, Cross-functionality, and Focus',
      ],
      correctAnswers: [1],
      explanation:
          'According to the 2020 Scrum Guide: Scrum is founded on empiricism and lean thinking. The three empirical pillars that uphold every implementation of Scrum are: Transparency, Inspection, and Adaptation.',
      topic: 'Scrum Theory',
      difficulty: 'easy',
    ),
    Question(
      id: 'q2',
      question:
          'Successful use of Scrum depends on people becoming more proficient in living five values. What are the five Scrum Values? (Choose 5)',
      options: [
        'Commitment',
        'Focus',
        'Openness',
        'Respect',
        'Courage',
        'Velocity',
        'Perfection',
      ],
      correctAnswers: [0, 1, 2, 3, 4],
      explanation:
          'The 2020 Scrum Guide defines five core values: Commitment, Focus, Openness, Respect, and Courage. These give direction to the Scrum Team with regard to their work, actions, and behavior.',
      topic: 'Scrum Theory',
      difficulty: 'medium',
    ),
    Question(
      id: 'q3',
      question:
          'What does it mean for a Scrum Team to be self-managing?',
      options: [
        'The Scrum Master manages the team and assigns work to each developer.',
        'The team internally decides who does what, when, and how.',
        'The team works without any Product Owner guidance.',
        'Project managers from outside dictate the delivery schedule.',
      ],
      correctAnswers: [1],
      explanation:
          'Scrum Teams are self-managing, meaning they internally decide who does what, when, and how, rather than being directed by people outside the team.',
      topic: 'Scrum Theory',
      difficulty: 'easy',
    ),
    Question(
      id: 'q4',
      question:
          'What is the recommended size for a Scrum Team according to the 2020 Scrum Guide?',
      options: [
        'Typically 10 or fewer people',
        'Strictly 7 plus or minus 2',
        'Exactly 3 to 9 members excluding Scrum Master',
        'Any size as long as work gets finished',
      ],
      correctAnswers: [0],
      explanation:
          'The Scrum Guide 2020 states: The Scrum Team is small enough to remain nimble and large enough to complete significant work within a Sprint, typically 10 or fewer people.',
      topic: 'Scrum Theory',
      difficulty: 'easy',
    ),
    Question(
      id: 'q5',
      question:
          'What should happen if an inspection shows that one or more aspects of a process deviate outside acceptable limits?',
      options: [
        'The process or the material being processed must be adjusted as soon as possible.',
        'The Scrum Team must immediately cancel the Sprint.',
        'A formal change request must be submitted to the steering committee.',
        'The team must continue working and wait until the end of the year.',
      ],
      correctAnswers: [0],
      explanation:
          'If any aspects of a process deviate outside acceptable limits or that the resulting product is unacceptable, the process being applied or the material being processed must be adjusted as soon as possible to minimize further deviation.',
      topic: 'Scrum Theory',
      difficulty: 'medium',
    ),

    // --- SCRUM ROLES / ACCOUNTABILITIES ---
    Question(
      id: 'q6',
      question:
          'Who is accountable for maximizing the value of the product resulting from the work of the Scrum Team?',
      options: [
        'The Scrum Master',
        'The Product Owner',
        'The Developers',
        'The Project Sponsor / Stakeholders',
      ],
      correctAnswers: [1],
      explanation:
          'The Product Owner is accountable for maximizing the value of the product resulting from the work of the Scrum Team.',
      topic: 'Scrum Roles',
      difficulty: 'easy',
    ),
    Question(
      id: 'q7',
      question:
          'Who has the sole authority to cancel a Sprint?',
      options: [
        'The Scrum Master',
        'The Developers',
        'Only the Product Owner',
        'The Chief Executive Officer or Key Stakeholders',
      ],
      correctAnswers: [2],
      explanation:
          'A Sprint could be cancelled if the Sprint Goal becomes obsolete. Only the Product Owner has the authority to cancel the Sprint.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),
    Question(
      id: 'q8',
      question:
          'What are primary accountabilities of the Scrum Master? (Choose 2)',
      options: [
        'Establishing Scrum as defined in the Scrum Guide',
        'Helping the Scrum Team improve its effectiveness by removing impediments',
        'Assigning tasks to individual Developers on a daily basis',
        'Deciding which features to release and setting release dates',
      ],
      correctAnswers: [0, 1],
      explanation:
          'The Scrum Master is accountable for: (1) establishing Scrum as defined in the Scrum Guide, and (2) the Scrum Team’s effectiveness by enabling the Scrum Team to improve its practices within the Scrum framework and removing impediments.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),
    Question(
      id: 'q9',
      question:
          'Who is responsible for sizing and estimating Product Backlog items?',
      options: [
        'The Product Owner with input from the CEO',
        'The Scrum Master based on historical velocity',
        'The Developers who will do the work',
        'An external Enterprise Architect',
      ],
      correctAnswers: [2],
      explanation:
          'The Developers who will be doing the work are responsible for the sizing. The Product Owner may influence the Developers by helping them understand and select trade-offs.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),
    Question(
      id: 'q10',
      question:
          'Can the Product Owner be a committee?',
      options: [
        'Yes, it is recommended to represent different business units democratically.',
        'No. The Product Owner is one person, not a committee.',
        'Yes, provided the team exceeds 15 developers.',
        'Yes, if approved by the Scrum Master.',
      ],
      correctAnswers: [1],
      explanation:
          'The Product Owner is one person, not a committee. The Product Owner may represent the needs of many stakeholders in the Product Backlog, but those wanting to change the Product Backlog can do so by trying to convince the Product Owner.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),
    Question(
      id: 'q11',
      question:
          'What are the Developers in the Scrum Team accountable for? (Choose 2)',
      options: [
        'Creating a plan for the Sprint, the Sprint Backlog',
        'Instilling quality by adhering to a Definition of Done',
        'Managing stakeholder relationships and product budget',
        'Conducting employee performance evaluations',
      ],
      correctAnswers: [0, 1],
      explanation:
          'Developers are always accountable for: (1) Creating a plan for the Sprint, the Sprint Backlog; (2) Instilling quality by adhering to a Definition of Done; (3) Adapting their plan each day toward the Sprint Goal; and (4) Holding each other accountable as professionals.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),

    // --- SCRUM EVENTS ---
    Question(
      id: 'q12',
      question:
          'What is the maximum timebox for the Daily Scrum?',
      options: [
        '15 minutes',
        '30 minutes',
        '1 hour for a 1-month Sprint',
        'There is no timebox as long as blockers are solved',
      ],
      correctAnswers: [0],
      explanation:
          'The Daily Scrum is a 15-minute event for the Developers of the Scrum Team. To reduce complexity, it is held at the same time and place every working day of the Sprint.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),
    Question(
      id: 'q13',
      question:
          'When does a new Sprint start?',
      options: [
        'On the first Monday of the calendar month',
        'Immediately after the conclusion of the previous Sprint',
        'After completing a Sprint 0 or hardening iteration',
        'Whenever the Product Owner finalizes all requirement specifications',
      ],
      correctAnswers: [1],
      explanation:
          'A new Sprint starts immediately after the conclusion of the previous Sprint. There are no gaps, testing Sprints, or hardening Sprints between Sprints.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),
    Question(
      id: 'q14',
      question:
          'What three topics are addressed in Sprint Planning according to the 2020 Scrum Guide?',
      options: [
        'Topic 1: Why is this Sprint valuable? / Topic 2: What can be Done this Sprint? / Topic 3: How will the chosen work get done?',
        'Topic 1: Who does what? / Topic 2: How much will it cost? / Topic 3: When is the release date?',
        'Topic 1: Bug review / Topic 2: Code optimization / Topic 3: Demo preparation',
        'Topic 1: Team velocity / Topic 2: Performance appraisals / Topic 3: Contract renewals',
      ],
      correctAnswers: [0],
      explanation:
          'Sprint Planning addresses three topics: Topic 1: Why is this Sprint valuable? (Sprint Goal) | Topic 2: What can be Done this Sprint? (Selection) | Topic 3: How will the chosen work get done? (Plan/Action items).',
      topic: 'Scrum Events',
      difficulty: 'medium',
    ),
    Question(
      id: 'q15',
      question:
          'What is the maximum timebox for the Sprint Review in a one-month Sprint?',
      options: [
        '2 hours',
        '4 hours',
        '8 hours',
        '1 full working day',
      ],
      correctAnswers: [1],
      explanation:
          'The Sprint Review is timeboxed to a maximum of four hours for a one-month Sprint. For shorter Sprints, the event is usually shorter.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),
    Question(
      id: 'q16',
      question:
          'What is the primary purpose of the Sprint Retrospective?',
      options: [
        'To demo the Increment to stakeholders and collect feedback',
        'To plan ways to increase quality and effectiveness for the next Sprint',
        'To report team velocity and individual billable hours to management',
        'To re-elect or change the Scrum Master and Product Owner',
      ],
      correctAnswers: [1],
      explanation:
          'The purpose of the Sprint Retrospective is to plan ways to increase quality and effectiveness. The Scrum Team inspects how the last Sprint went with regards to individuals, interactions, processes, tools, and their Definition of Done.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),
    Question(
      id: 'q17',
      question:
          'Who is required to participate in the Daily Scrum?',
      options: [
        'The Scrum Master and the Product Owner',
        'The Developers',
        'The entire organization and interested stakeholders',
        'The Project Manager and the Tech Lead',
      ],
      correctAnswers: [1],
      explanation:
          'The Daily Scrum is an event for the Developers of the Scrum Team. If the Product Owner or Scrum Master are actively working on items in the Sprint Backlog, they participate as Developers.',
      topic: 'Scrum Events',
      difficulty: 'medium',
    ),
    Question(
      id: 'q18',
      question:
          'What is the maximum timebox for a Sprint Retrospective for a one-month Sprint?',
      options: [
        '1 hour',
        '3 hours',
        '4 hours',
        '8 hours',
      ],
      correctAnswers: [1],
      explanation:
          'The Sprint Retrospective is timeboxed to a maximum of three hours for a one-month Sprint. For shorter Sprints, the event is usually shorter.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),

    // --- SCRUM ARTIFACTS & COMMITMENTS ---
    Question(
      id: 'q19',
      question:
          'What is the commitment contained within the Product Backlog?',
      options: [
        'The Sprint Goal',
        'The Product Goal',
        'The Definition of Done',
        'The Roadmap Milestones',
      ],
      correctAnswers: [1],
      explanation:
          'In the 2020 Scrum Guide, each artifact contains a commitment: Product Backlog commitment is the Product Goal; Sprint Backlog commitment is the Sprint Goal; Increment commitment is the Definition of Done.',
      topic: 'Scrum Artifacts',
      difficulty: 'easy',
    ),
    Question(
      id: 'q20',
      question:
          'What is the commitment contained within the Sprint Backlog?',
      options: [
        'The Sprint Goal',
        'The Product Goal',
        'The Definition of Done',
        'The Burn-down Chart',
      ],
      correctAnswers: [0],
      explanation:
          'The commitment for the Sprint Backlog is the Sprint Goal. It describes the single objective for the Sprint that provides flexibility in terms of the exact work needed to achieve it.',
      topic: 'Scrum Artifacts',
      difficulty: 'easy',
    ),
    Question(
      id: 'q21',
      question:
          'What is the commitment contained within the Increment?',
      options: [
        'The Sprint Goal',
        'The Product Goal',
        'The Definition of Done',
        'The User Acceptance Testing Sign-off',
      ],
      correctAnswers: [2],
      explanation:
          'The commitment for the Increment is the Definition of Done. The moment a Product Backlog item meets the Definition of Done, an Increment is born.',
      topic: 'Scrum Artifacts',
      difficulty: 'easy',
    ),
    Question(
      id: 'q22',
      question:
          'What happens if a Product Backlog item does not meet the Definition of Done by the end of the Sprint?',
      options: [
        'It can still be demonstrated at the Sprint Review as partially completed work.',
        'It cannot be released or presented at the Sprint Review; it returns to the Product Backlog for future consideration.',
        'The Sprint is extended by a few days to finish it.',
        'The Product Owner must approve a technical debt waiver.',
      ],
      correctAnswers: [1],
      explanation:
          'If a Product Backlog item does not meet the Definition of Done, it cannot be released or even presented at the Sprint Review. Instead, it returns to the Product Backlog for future consideration.',
      topic: 'Scrum Artifacts',
      difficulty: 'hard',
    ),
    Question(
      id: 'q23',
      question:
          'What components make up the Sprint Backlog? (Choose 3)',
      options: [
        'The Sprint Goal (Why)',
        'The set of Product Backlog items selected for the Sprint (What)',
        'An actionable plan for delivering the Increment (How)',
        'The formal sign-off report from the Quality Assurance manager',
      ],
      correctAnswers: [0, 1, 2],
      explanation:
          'The Sprint Backlog is composed of: (1) The Sprint Goal (why), (2) the set of Product Backlog items selected for the Sprint (what), and (3) an actionable plan for delivering the Increment (how).',
      topic: 'Scrum Artifacts',
      difficulty: 'medium',
    ),
    Question(
      id: 'q24',
      question:
          'When can an Increment be delivered / released to stakeholders?',
      options: [
        'Only after the Sprint Review has ended',
        'Only at the end of the quarter after executive sign-off',
        'At any time during the Sprint when it meets the Definition of Done and provides value',
        'Never prior to a formal hardening iteration',
      ],
      correctAnswers: [2],
      explanation:
          'An Increment may be delivered to stakeholders prior to the end of the Sprint. The Sprint Review should never be considered a gate to releasing value.',
      topic: 'Scrum Artifacts',
      difficulty: 'hard',
    ),
    Question(
      id: 'q25',
      question:
          'Who is responsible for ordering the items in the Product Backlog?',
      options: [
        'The Scrum Master',
        'The Developers',
        'The Product Owner',
        'The lead software architect',
      ],
      correctAnswers: [2],
      explanation:
          'The Product Owner is accountable for effective Product Backlog management, which includes ordering Product Backlog items to optimize value.',
      topic: 'Scrum Artifacts',
      difficulty: 'easy',
    ),
    Question(
      id: 'q26',
      question:
          'Can scope be clarified and renegotiated during the Sprint?',
      options: [
        'No, scope is strictly locked after Sprint Planning.',
        'Yes, scope may be clarified and renegotiated with the Product Owner as more is learned.',
        'Only if the Scrum Master approves an official scope variance request.',
        'Scope can only be reduced, never expanded under any circumstances.',
      ],
      correctAnswers: [1],
      explanation:
          'No changes are made that would endanger the Sprint Goal. However, scope may be clarified and renegotiated with the Product Owner as more is learned.',
      topic: 'Scrum Theory',
      difficulty: 'medium',
    ),
    Question(
      id: 'q27',
      question:
          'Who does the Scrum Master serve? (Choose 3)',
      options: [
        'The Scrum Team',
        'The Product Owner',
        'The Organization',
        'The Human Resources committee exclusively',
      ],
      correctAnswers: [0, 1, 2],
      explanation:
          'The Scrum Master serves the Scrum Team, the Product Owner, and the organization in several ways described in the Scrum Guide.',
      topic: 'Scrum Roles',
      difficulty: 'medium',
    ),
    Question(
      id: 'q28',
      question:
          'What is the maximum duration of a Sprint in Scrum?',
      options: [
        '2 weeks',
        'One month or less',
        '3 months',
        '6 months',
      ],
      correctAnswers: [1],
      explanation:
          'Sprints are fixed length events of one month or less to create consistency. A new Sprint starts immediately after the conclusion of the previous Sprint.',
      topic: 'Scrum Events',
      difficulty: 'easy',
    ),
    Question(
      id: 'q29',
      question:
          'Who creates the Definition of Done if it is not an organizational standard?',
      options: [
        'The Scrum Team',
        'The Product Owner alone',
        'The Scrum Master alone',
        'An independent Quality Assurance department',
      ],
      correctAnswers: [0],
      explanation:
          'If the Definition of Done for an Increment is not part of the standards of the organization, the Scrum Team must create a Definition of Done appropriate for the product.',
      topic: 'Scrum Artifacts',
      difficulty: 'hard',
    ),
    Question(
      id: 'q30',
      question:
          'What is the passing score for the official Scrum.org Professional Scrum Master I (PSM I) exam?',
      options: [
        '70%',
        '75%',
        '80%',
        '85% (68 out of 80 questions)',
      ],
      correctAnswers: [3],
      explanation:
          'The official Scrum.org PSM I exam consists of 80 multiple choice questions to be completed in 60 minutes, with a required passing score of 85% (at least 68 correct answers).',
      topic: 'Scrum Theory',
      difficulty: 'easy',
    ),
  ];
}
