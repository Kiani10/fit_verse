const Map<String, Map<String, dynamic>> dietDetails = {
  "Salmon": {
    "calories": "250 kcal",
    "nutrients": {
      "Protein": "25g",
      "Carbs": "0g",
      "Fats": "15g",
    },
    "ingredients": [
      "• 1 grilled salmon fillet",
      "• Lemon & herbs",
      "• Steamed vegetables"
    ],
    "image": "assets/images/salmon.png",
  },
  "Oatmeal": {
    "calories": "200 kcal",
    "nutrients": {
      "Protein": "6g",
      "Carbs": "33g",
      "Fats": "3g",
    },
    "ingredients": [
      "• 1/2 cup oats",
      "• 1 cup milk or water",
      "• Topped with fruits/nuts"
    ],
    "image": "assets/images/oatmeal.png",
  },
  "Grilled Chicken": {
    "calories": "220 kcal",
    "nutrients": {
      "Protein": "35g",
      "Carbs": "0g",
      "Fats": "8g",
    },
    "ingredients": [
      "• 1 chicken breast",
      "• Olive oil & spices",
      "• Grilled till golden"
    ],
    "image": "assets/images/grilled_chicken.png",
  },
};

/// kExerciseMeta maps the exercise name shown on the card to the
/// data the detail screen needs.  Update imagePath or reps/duration
/// anytime without touching UI code.
final Map<String, Map<String, dynamic>> kExerciseMeta = {
  'Squats': {
    'imagePath': 'assets/exercise_images/Squats.png',
    'repsOrDuration': '16 reps',
    'instructions': [
      'Stand with feet shoulder‑width apart, toes slightly out.',
      'Brace core, hinge hips back and bend knees to lower.',
      'Descend until thighs are parallel (or comfortable depth).',
      'Drive through heels to stand, squeezing glutes at the top.'
    ],
    'commonMistakes': [
      'Knees caving inward—push them outward.',
      'Rising onto toes—keep weight on mid‑foot/heels.',
      'Rounded back—maintain a neutral spine.',
      'Shallow depth—work toward full range.'
    ],
  },
  'Pushups': {
    'imagePath': 'assets/exercise_images/Pushups.png',
    'repsOrDuration': '12 reps',
    'instructions': [
      'Start in a high plank, hands slightly wider than shoulders.',
      'Lower body as one unit until chest nearly touches the floor.',
      'Press through palms to return to start, elbows ~45° out.',
    ],
    'commonMistakes': [
      'Flaring elbows—strain on shoulders.',
      'Sagging hips—engage core.',
      'Partial range—aim for full depth.',
      'Hands too far forward—wrists below shoulders.'
    ],
  },
  'Lunges': {
    'imagePath': 'assets/exercise_images/Lunges.png',
    'repsOrDuration': '12 reps',
    'instructions': [
      'Stand tall, step forward and lower until both knees are 90°.',
      'Front knee over ankle; back knee hovers above floor.',
      'Push through front heel to return; alternate legs.'
    ],
    'commonMistakes': [
      'Front knee past toes.',
      'Leaning torso forward.',
      'Pushing off toes instead of heel.',
      'Knee collapsing inward.'
    ],
  },
  'Plank': {
    'imagePath': 'assets/exercise_images/Plank.png',
    'repsOrDuration': '01:00',
    'instructions': [
      'Forearm plank—elbows under shoulders, legs extended.',
      'Form a straight line head‑to‑heels, core & glutes tight.',
      'Hold while breathing steadily.'
    ],
    'commonMistakes': [
      'Sagging hips.',
      'Piked hips (V‑shape).',
      'Looking forward/up—neck strain.',
      'Holding breath.'
    ],
  },
};
