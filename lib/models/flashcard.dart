class Flashcard {
  final String id;
  final String termEn;
  final String termVi;
  final String category;
  final String definition;
  final List<String> keyPoints;

  const Flashcard({
    required this.id,
    required this.termEn,
    required this.termVi,
    required this.category,
    required this.definition,
    required this.keyPoints,
  });

  static const List<Flashcard> defaultCards = [
    Flashcard(
      id: 'f1',
      termEn: 'Empiricism',
      termVi: 'Empirical Process Control',
      category: 'Theory',
      definition: 'Scrum is founded on empiricism: knowledge comes from experience and making decisions based on what is observed.',
      keyPoints: [
        '3 Pillars: Transparency, Inspection, and Adaptation.',
        'Inspection without adaptation is considered pointless in Scrum.',
      ],
    ),
    Flashcard(
      id: 'f2',
      termEn: 'Scrum Values',
      termVi: '5 Core Scrum Values',
      category: 'Theory',
      definition: 'Fundamental values that guide team behavior, interactions, and working culture.',
      keyPoints: [
        'Commitment: Committing to achieving goals and supporting each other.',
        'Focus: Primary focus on the work of the Sprint to make best progress.',
        'Openness: Open about all the work and the challenges.',
        'Respect: Respect each other to be capable, independent people.',
        'Courage: Courage to do the right thing and work on tough problems.',
      ],
    ),
    Flashcard(
      id: 'f3',
      termEn: 'Scrum Master',
      termVi: 'True Leader & Coach',
      category: 'Accountabilities',
      definition: 'Accountable for establishing Scrum as defined in the Scrum Guide and improving team effectiveness.',
      keyPoints: [
        'Acts as a true leader who serves the Scrum Team and the larger organization.',
        'Causes the removal of impediments to the Scrum Team’s progress.',
        'Ensures that all Scrum events take place and are positive, productive, and kept within timeboxes.',
      ],
    ),
    Flashcard(
      id: 'f4',
      termEn: 'Product Owner',
      termVi: 'Value Maximizer',
      category: 'Accountabilities',
      definition: 'Accountable for maximizing the value of the product resulting from the work of the Scrum Team.',
      keyPoints: [
        'One single person, never a committee.',
        'Develops and explicitly communicates the Product Goal.',
        'Creates and clearly orders Product Backlog items.',
      ],
    ),
    Flashcard(
      id: 'f5',
      termEn: 'Developers',
      termVi: 'Creators of usable Increment',
      category: 'Accountabilities',
      definition: 'The people in the Scrum Team committed to creating any aspect of a usable Increment each Sprint.',
      keyPoints: [
        'Self-managing: deciding who does what, when, and how.',
        'Creating a plan for the Sprint (Sprint Backlog).',
        'Instilling quality by adhering to the Definition of Done.',
      ],
    ),
    Flashcard(
      id: 'f6',
      termEn: 'The Sprint',
      termVi: 'Container for all other events',
      category: 'Events',
      definition: 'A fixed length event of one month or less to create consistency. A new Sprint starts immediately after the conclusion of the previous Sprint.',
      keyPoints: [
        'No changes are made that would endanger the Sprint Goal.',
        'Quality goals do not decrease.',
        'Only the Product Owner has the authority to cancel the Sprint.',
      ],
    ),
    Flashcard(
      id: 'f7',
      termEn: 'Sprint Planning',
      termVi: 'Initiates the Sprint',
      category: 'Events',
      definition: 'Sets out the work to be performed for the Sprint by laying out why it is valuable, what can be done, and how it will be done.',
      keyPoints: [
        'Timebox: Maximum 8 hours for a one-month Sprint (shorter for shorter Sprints).',
        'Addresses 3 topics: Topic 1 (Why/Sprint Goal), Topic 2 (What), Topic 3 (How).',
      ],
    ),
    Flashcard(
      id: 'f8',
      termEn: 'Daily Scrum',
      termVi: 'Inspect progress toward Sprint Goal',
      category: 'Events',
      definition: 'A 15-minute event for the Developers of the Scrum Team to inspect progress toward the Sprint Goal and adapt the Sprint Backlog as necessary.',
      keyPoints: [
        'Timebox: Strictly 15 minutes, held at the same time and place every working day.',
        'Exclusively for the Developers (Scrum Master & PO participate only if working on Backlog items).',
        'Improves communications, identifies impediments, and promotes quick decision-making.',
      ],
    ),
    Flashcard(
      id: 'f9',
      termEn: 'Sprint Review',
      termVi: 'Inspect Sprint outcome & adapt Backlog',
      category: 'Events',
      definition: 'Inspect the outcome of the Sprint and determine future adaptations. The Scrum Team presents the results of their work to key stakeholders.',
      keyPoints: [
        'Timebox: Maximum 4 hours for a one-month Sprint.',
        'A collaborative working session, never just a passive demonstration or status report.',
        'Attendees collaborate on what to do next based on marketplace conditions.',
      ],
    ),
    Flashcard(
      id: 'f10',
      termEn: 'Sprint Retrospective',
      termVi: 'Plan ways to increase quality & effectiveness',
      category: 'Events',
      definition: 'Inspect how the last Sprint went with regards to individuals, interactions, processes, tools, and their Definition of Done.',
      keyPoints: [
        'Timebox: Maximum 3 hours for a one-month Sprint.',
        'Identifies the most helpful changes to improve effectiveness.',
        'Actionable improvement items may be added to the Sprint Backlog for the next Sprint.',
      ],
    ),
    Flashcard(
      id: 'f11',
      termEn: 'Product Backlog & Product Goal',
      termVi: 'Artifact & Commitment',
      category: 'Artifacts',
      definition: 'An emergent, ordered list of what is needed to improve the product. It is the single source of work undertaken by the Scrum Team.',
      keyPoints: [
        'Commitment: The Product Goal (long-term objective for the Scrum Team).',
        'The Scrum Team must fulfill (or abandon) one objective before taking on the next.',
      ],
    ),
    Flashcard(
      id: 'f12',
      termEn: 'Sprint Backlog & Sprint Goal',
      termVi: 'Artifact & Commitment',
      category: 'Artifacts',
      definition: 'Composed of the Sprint Goal (why), the selected Product Backlog items (what), and an actionable plan for delivery (how).',
      keyPoints: [
        'Commitment: The Sprint Goal.',
        'It is a plan by and for the Developers.',
        'Updated throughout the Sprint as more is learned.',
      ],
    ),
    Flashcard(
      id: 'f13',
      termEn: 'Increment & Definition of Done',
      termVi: 'Artifact & Commitment',
      category: 'Artifacts',
      definition: 'A concrete stepping stone toward the Product Goal. Each Increment is additive to all prior Increments and thoroughly verified.',
      keyPoints: [
        'Commitment: Definition of Done (DoD).',
        'If a Product Backlog item does not meet the DoD, it cannot be released or presented at Sprint Review.',
        'Multiple Increments may be created and delivered at any time within a Sprint.',
      ],
    ),
  ];
}
