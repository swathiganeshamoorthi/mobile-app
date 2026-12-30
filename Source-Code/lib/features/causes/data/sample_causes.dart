import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:flutter/material.dart';

const sampleCauses = <Cause>[
  Cause(
    id: 'school-kits',
    title: 'School kits for every child',
    organization: 'Bright Futures Collective',
    category: 'Education',
    raised: 6840,
    goal: 10000,
    daysLeft: 12,
    icon: Icons.menu_book_rounded,
    color: Color(0xFFFFE6B8),
    description:
        'Help local students start the school year with the books and supplies they need.',
  ),
  Cause(
    id: 'community-garden',
    title: 'Grow a neighborhood garden',
    organization: 'Green Block Project',
    category: 'Environment',
    raised: 4320,
    goal: 7500,
    daysLeft: 8,
    icon: Icons.yard_rounded,
    color: Color(0xFFD8F0D8),
    description:
        'Turn an empty lot into a welcoming garden with fresh food for nearby families.',
  ),
  Cause(
    id: 'warm-meals',
    title: 'A warm meal, shared together',
    organization: 'Open Table Community',
    category: 'Community',
    raised: 9250,
    goal: 12000,
    daysLeft: 19,
    icon: Icons.soup_kitchen_rounded,
    color: Color(0xFFFFDFD5),
    description:
        'Keep the community kitchen serving nourishing meals and companionship.',
  ),
  Cause(
    id: 'animal-care',
    title: 'Care for rescued companions',
    organization: 'Second Chance Animal Care',
    category: 'Animals',
    raised: 3180,
    goal: 6000,
    daysLeft: 15,
    icon: Icons.pets_rounded,
    color: Color(0xFFE6DFFF),
    description:
        'Support vet visits, food, and safe shelter for animals waiting for a home.',
  ),
];
