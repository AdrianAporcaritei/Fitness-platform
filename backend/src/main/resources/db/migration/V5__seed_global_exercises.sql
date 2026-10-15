-- Global exercise library: 100 exercises with English names and instructions.
-- Ids are fixed (e0000000-0000-4000-8000-000000000NNN) so later migrations can refer to them.
-- Note: this file is also executed by the test base; keep it free of Flyway placeholders.
INSERT INTO exercise (id, name, primary_muscle_group, secondary_muscle_groups, equipment, instructions) VALUES
    -- 1. Barbell Bench Press
    ('e0000000-0000-4000-8000-000000000001', 'Barbell Bench Press', 'CHEST', ARRAY['TRICEPS', 'SHOULDERS']::varchar[], 'BARBELL',
     E'Lie on the bench with eyes under the bar, feet flat, shoulder blades pinched together.\nLower the bar to the mid chest with control, then press it up until your arms are straight.\nAvoid bouncing the bar off your chest or lifting your hips off the bench.'),
    -- 2. Incline Barbell Bench Press
    ('e0000000-0000-4000-8000-000000000002', 'Incline Barbell Bench Press', 'CHEST', ARRAY['SHOULDERS', 'TRICEPS']::varchar[], 'BARBELL',
     E'Set the bench to a 30 degree incline and grip the bar slightly wider than shoulder width.\nLower the bar to your upper chest, elbows about 45 degrees from your body.\nPress back up in a straight line. Avoid a steep incline that turns it into a shoulder press.'),
    -- 3. Dumbbell Bench Press
    ('e0000000-0000-4000-8000-000000000003', 'Dumbbell Bench Press', 'CHEST', ARRAY['TRICEPS', 'SHOULDERS']::varchar[], 'DUMBBELL',
     E'Sit on the bench with a dumbbell on each thigh, then lie back and bring them to chest level.\nPress up until your arms are straight, keeping wrists stacked over elbows.\nLower slowly until you feel a stretch in the chest. Avoid letting the dumbbells drift far apart.'),
    -- 4. Incline Dumbbell Press
    ('e0000000-0000-4000-8000-000000000004', 'Incline Dumbbell Press', 'CHEST', ARRAY['SHOULDERS', 'TRICEPS']::varchar[], 'DUMBBELL',
     E'Set the bench to a 30 degree incline and hold the dumbbells at upper chest height.\nPress up and slightly together until your arms are straight.\nLower with control. Avoid flaring your elbows straight out to the sides.'),
    -- 5. Dumbbell Fly
    ('e0000000-0000-4000-8000-000000000005', 'Dumbbell Fly', 'CHEST', ARRAY['SHOULDERS']::varchar[], 'DUMBBELL',
     E'Lie on a flat bench with dumbbells above your chest and a slight bend in your elbows.\nOpen your arms wide in an arc until you feel a stretch across the chest.\nBring the dumbbells back together along the same arc. Avoid straightening or deeply bending the elbows.'),
    -- 6. Cable Crossover
    ('e0000000-0000-4000-8000-000000000006', 'Cable Crossover', 'CHEST', ARRAY['SHOULDERS']::varchar[], 'CABLE',
     E'Set the pulleys high, stand in a split stance and hold a handle in each hand.\nWith a slight bend in your elbows, sweep your hands down and together in front of your hips.\nReturn slowly until you feel a chest stretch. Avoid swinging your torso.'),
    -- 7. Machine Chest Press
    ('e0000000-0000-4000-8000-000000000007', 'Machine Chest Press', 'CHEST', ARRAY['TRICEPS', 'SHOULDERS']::varchar[], 'MACHINE',
     E'Adjust the seat so the handles line up with your mid chest.\nPress the handles forward until your arms are almost straight.\nReturn slowly without letting the weight stack touch down. Avoid shrugging your shoulders.'),
    -- 8. Pec Deck Fly
    ('e0000000-0000-4000-8000-000000000008', 'Pec Deck Fly', 'CHEST', ARRAY['SHOULDERS']::varchar[], 'MACHINE',
     E'Adjust the seat so your elbows are level with your chest and your back rests against the pad.\nBring the pads together in front of you with a slight elbow bend.\nOpen slowly until you feel a stretch. Avoid going back further than is comfortable for your shoulders.'),
    -- 9. Push-Up
    ('e0000000-0000-4000-8000-000000000009', 'Push-Up', 'CHEST', ARRAY['TRICEPS', 'SHOULDERS', 'ABS']::varchar[], 'BODYWEIGHT',
     E'Place your hands slightly wider than your shoulders and form a straight line from head to heels.\nLower your chest to just above the floor with elbows about 45 degrees from your body.\nPush back up while keeping your core tight. Avoid sagging hips.'),
    -- 10. Chest Dip
    ('e0000000-0000-4000-8000-000000000010', 'Chest Dip', 'CHEST', ARRAY['TRICEPS', 'SHOULDERS']::varchar[], 'BODYWEIGHT',
     E'Grip the parallel bars, lean your torso forward and bend your knees behind you.\nLower until you feel a stretch in the chest, then push back up.\nKeep your elbows slightly out. Avoid dropping so low that your shoulders hurt.'),
    -- 11. Smith Machine Incline Press
    ('e0000000-0000-4000-8000-000000000011', 'Smith Machine Incline Press', 'CHEST', ARRAY['SHOULDERS', 'TRICEPS']::varchar[], 'SMITH_MACHINE',
     E'Set a bench at a 30 degree incline under the Smith bar and unrack with a shoulder width grip.\nLower the bar to your upper chest with control.\nPress back up until your arms are straight. Avoid placing the bench so far back that the bar travels over your face.'),
    -- 12. Conventional Deadlift
    ('e0000000-0000-4000-8000-000000000012', 'Conventional Deadlift', 'BACK', ARRAY['GLUTES', 'HAMSTRINGS', 'FOREARMS']::varchar[], 'BARBELL',
     E'Stand with the bar over mid foot, hinge to grip it just outside your legs, chest up and back flat.\nPush the floor away and drag the bar up your legs until you stand tall.\nLower by pushing your hips back. Avoid rounding your lower back or jerking the bar off the floor.'),
    -- 13. Barbell Bent-Over Row
    ('e0000000-0000-4000-8000-000000000013', 'Barbell Bent-Over Row', 'BACK', ARRAY['BICEPS', 'FOREARMS']::varchar[], 'BARBELL',
     E'Hold the bar and hinge forward until your torso is about 45 degrees, back flat.\nPull the bar to your lower ribs, squeezing your shoulder blades together.\nLower slowly. Avoid using momentum or standing up as you pull.'),
    -- 14. Pull-Up
    ('e0000000-0000-4000-8000-000000000014', 'Pull-Up', 'BACK', ARRAY['BICEPS', 'FOREARMS']::varchar[], 'BODYWEIGHT',
     E'Hang from the bar with a grip just wider than your shoulders and shoulders pulled down.\nPull your chest toward the bar until your chin clears it.\nLower to a full hang under control. Avoid kicking or swinging.'),
    -- 15. Chin-Up
    ('e0000000-0000-4000-8000-000000000015', 'Chin-Up', 'BACK', ARRAY['BICEPS']::varchar[], 'BODYWEIGHT',
     E'Hang from the bar with an underhand grip at shoulder width.\nPull until your chin is above the bar, leading with your chest.\nLower fully under control. Avoid cutting the range of motion short.'),
    -- 16. Lat Pulldown
    ('e0000000-0000-4000-8000-000000000016', 'Lat Pulldown', 'BACK', ARRAY['BICEPS']::varchar[], 'CABLE',
     E'Sit with your thighs secured under the pad and grip the bar wider than your shoulders.\nPull the bar to your upper chest while leaning back slightly.\nReturn slowly with your arms straight. Avoid pulling the bar behind your neck.'),
    -- 17. Seated Cable Row
    ('e0000000-0000-4000-8000-000000000017', 'Seated Cable Row', 'BACK', ARRAY['BICEPS']::varchar[], 'CABLE',
     E'Sit tall with your feet on the platform, knees slightly bent, and hold the handle.\nPull the handle to your belly button, squeezing your shoulder blades together.\nExtend your arms slowly. Avoid rocking your torso back and forth.'),
    -- 18. One-Arm Dumbbell Row
    ('e0000000-0000-4000-8000-000000000018', 'One-Arm Dumbbell Row', 'BACK', ARRAY['BICEPS']::varchar[], 'DUMBBELL',
     E'Place one knee and hand on a bench, with a dumbbell in the other hand hanging below your shoulder.\nPull the dumbbell toward your hip, keeping your elbow close to your body.\nLower until your arm is straight. Avoid twisting your torso.'),
    -- 19. T-Bar Row
    ('e0000000-0000-4000-8000-000000000019', 'T-Bar Row', 'BACK', ARRAY['BICEPS']::varchar[], 'BARBELL',
     E'Straddle a loaded T-bar, hinge forward with a flat back and grip the handle.\nPull the weight toward your chest, squeezing your shoulder blades.\nLower under control. Avoid rounding your back or jerking the weight.'),
    -- 20. Chest-Supported Machine Row
    ('e0000000-0000-4000-8000-000000000020', 'Chest-Supported Machine Row', 'BACK', ARRAY['BICEPS']::varchar[], 'MACHINE',
     E'Set the chest pad so you can reach the handles with your arms straight.\nPull the handles back until your elbows pass your torso.\nReturn slowly. Avoid lifting your chest off the pad.'),
    -- 21. Straight-Arm Cable Pulldown
    ('e0000000-0000-4000-8000-000000000021', 'Straight-Arm Cable Pulldown', 'BACK', ARRAY[]::varchar[], 'CABLE',
     E'Stand facing a high pulley with a bar or rope, arms straight and a slight hip hinge.\nKeep your arms straight and pull the handle down to your thighs.\nReturn slowly. Avoid bending your elbows or swinging your body.'),
    -- 22. Assisted Pull-Up
    ('e0000000-0000-4000-8000-000000000022', 'Assisted Pull-Up', 'BACK', ARRAY['BICEPS']::varchar[], 'MACHINE',
     E'Set the assist weight, kneel or stand on the platform and grip the bar just wider than your shoulders.\nPull your chest toward the bar until your chin clears it.\nLower under control. Avoid using so much assistance that the movement becomes too easy.'),
    -- 23. Inverted Row
    ('e0000000-0000-4000-8000-000000000023', 'Inverted Row', 'BACK', ARRAY['BICEPS']::varchar[], 'BODYWEIGHT',
     E'Lie under a low bar, hang with your arms straight and your body in a straight line.\nPull your chest to the bar, squeezing your shoulder blades.\nLower slowly. Avoid letting your hips sag.'),
    -- 24. Back Extension
    ('e0000000-0000-4000-8000-000000000024', 'Back Extension', 'BACK', ARRAY['GLUTES', 'HAMSTRINGS']::varchar[], 'OTHER',
     E'Lie face down on the bench with your hips on the pad and ankles secured.\nLower your torso, then raise it until your body forms a straight line.\nAvoid arching beyond a straight line at the top.'),
    -- 25. Barbell Shrug
    ('e0000000-0000-4000-8000-000000000025', 'Barbell Shrug', 'BACK', ARRAY['FOREARMS']::varchar[], 'BARBELL',
     E'Stand holding a barbell in front of your thighs with your arms straight.\nLift your shoulders straight up toward your ears and pause for a moment.\nLower slowly. Avoid rolling your shoulders.'),
    -- 26. Dumbbell Shrug
    ('e0000000-0000-4000-8000-000000000026', 'Dumbbell Shrug', 'BACK', ARRAY['FOREARMS']::varchar[], 'DUMBBELL',
     E'Stand holding a dumbbell in each hand at your sides.\nLift your shoulders straight up toward your ears and pause for a moment.\nLower slowly. Avoid bending your elbows to help.'),
    -- 27. Band Pull-Apart
    ('e0000000-0000-4000-8000-000000000027', 'Band Pull-Apart', 'SHOULDERS', ARRAY['BACK']::varchar[], 'BAND',
     E'Hold a light band in front of you at chest height with your arms straight.\nPull the band apart until it touches your chest, squeezing your shoulder blades.\nReturn slowly. Avoid shrugging your shoulders.'),
    -- 28. Overhead Barbell Press
    ('e0000000-0000-4000-8000-000000000028', 'Overhead Barbell Press', 'SHOULDERS', ARRAY['TRICEPS']::varchar[], 'BARBELL',
     E'Stand with the bar at collarbone height and your grip just outside your shoulders.\nPress the bar overhead, moving your head back and then forward under it.\nLower to your collarbone. Avoid leaning back or arching your lower back.'),
    -- 29. Seated Dumbbell Shoulder Press
    ('e0000000-0000-4000-8000-000000000029', 'Seated Dumbbell Shoulder Press', 'SHOULDERS', ARRAY['TRICEPS']::varchar[], 'DUMBBELL',
     E'Sit with back support and hold the dumbbells at shoulder height.\nPress them overhead until your arms are almost straight.\nLower with control. Avoid arching your lower back.'),
    -- 30. Arnold Press
    ('e0000000-0000-4000-8000-000000000030', 'Arnold Press', 'SHOULDERS', ARRAY['TRICEPS']::varchar[], 'DUMBBELL',
     E'Sit and hold the dumbbells in front of your chest with palms facing you.\nRotate your palms outward as you press up overhead.\nReverse the movement on the way down. Avoid using momentum.'),
    -- 31. Dumbbell Lateral Raise
    ('e0000000-0000-4000-8000-000000000031', 'Dumbbell Lateral Raise', 'SHOULDERS', ARRAY[]::varchar[], 'DUMBBELL',
     E'Stand with a dumbbell in each hand at your sides and a slight elbow bend.\nRaise your arms out to the sides until they are at shoulder height.\nLower slowly. Avoid swinging or shrugging.'),
    -- 32. Cable Lateral Raise
    ('e0000000-0000-4000-8000-000000000032', 'Cable Lateral Raise', 'SHOULDERS', ARRAY[]::varchar[], 'CABLE',
     E'Set a low pulley and stand sideways to it, holding the handle with the far hand.\nRaise your arm out to the side to shoulder height.\nLower slowly. Avoid leaning away to lift more weight.'),
    -- 33. Dumbbell Front Raise
    ('e0000000-0000-4000-8000-000000000033', 'Dumbbell Front Raise', 'SHOULDERS', ARRAY['CHEST']::varchar[], 'DUMBBELL',
     E'Stand with the dumbbells in front of your thighs, palms facing you.\nRaise one or both arms forward to shoulder height.\nLower with control. Avoid swinging your torso.'),
    -- 34. Reverse Dumbbell Fly
    ('e0000000-0000-4000-8000-000000000034', 'Reverse Dumbbell Fly', 'SHOULDERS', ARRAY['BACK']::varchar[], 'DUMBBELL',
     E'Hinge forward with a flat back and dumbbells hanging below your shoulders.\nRaise your arms out to the sides, squeezing your shoulder blades.\nLower slowly. Avoid using momentum or shrugging.'),
    -- 35. Face Pull
    ('e0000000-0000-4000-8000-000000000035', 'Face Pull', 'SHOULDERS', ARRAY['BACK']::varchar[], 'CABLE',
     E'Set a rope on a pulley at face height and pull it toward your face with your elbows high.\nPull the ends apart beside your ears and squeeze your shoulder blades.\nReturn slowly. Avoid leaning back or using heavy weight.'),
    -- 36. Machine Shoulder Press
    ('e0000000-0000-4000-8000-000000000036', 'Machine Shoulder Press', 'SHOULDERS', ARRAY['TRICEPS']::varchar[], 'MACHINE',
     E'Adjust the seat so the handles are at shoulder height.\nPress the handles overhead until your arms are almost straight.\nLower with control. Avoid arching your lower back.'),
    -- 37. Upright Row
    ('e0000000-0000-4000-8000-000000000037', 'Upright Row', 'SHOULDERS', ARRAY['BACK', 'BICEPS']::varchar[], 'EZ_BAR',
     E'Hold the EZ bar in front of your thighs with a grip narrower than your shoulders.\nPull the bar up toward your chest, leading with your elbows.\nLower slowly. Avoid raising your elbows above shoulder height or swinging.'),
    -- 38. Reverse Pec Deck
    ('e0000000-0000-4000-8000-000000000038', 'Reverse Pec Deck', 'SHOULDERS', ARRAY['BACK']::varchar[], 'MACHINE',
     E'Sit facing the pad with your chest supported and arms straight ahead.\nOpen your arms out to the sides until your hands are in line with your shoulders.\nReturn slowly. Avoid shrugging or pushing with your wrists.'),
    -- 39. Barbell Curl
    ('e0000000-0000-4000-8000-000000000039', 'Barbell Curl', 'BICEPS', ARRAY['FOREARMS']::varchar[], 'BARBELL',
     E'Stand with the bar in front of your thighs and your palms facing out.\nCurl the bar up to your shoulders while keeping your elbows at your sides.\nLower slowly. Avoid swinging your body.'),
    -- 40. EZ-Bar Curl
    ('e0000000-0000-4000-8000-000000000040', 'EZ-Bar Curl', 'BICEPS', ARRAY['FOREARMS']::varchar[], 'EZ_BAR',
     E'Stand holding the EZ bar on the angled grips.\nCurl the bar up to your shoulders, keeping your elbows pinned to your sides.\nLower under control. Avoid leaning back.'),
    -- 41. Dumbbell Curl
    ('e0000000-0000-4000-8000-000000000041', 'Dumbbell Curl', 'BICEPS', ARRAY['FOREARMS']::varchar[], 'DUMBBELL',
     E'Stand with a dumbbell in each hand, palms facing forward.\nCurl the weights up to your shoulders without moving your elbows.\nLower slowly. Avoid swinging.'),
    -- 42. Hammer Curl
    ('e0000000-0000-4000-8000-000000000042', 'Hammer Curl', 'BICEPS', ARRAY['FOREARMS']::varchar[], 'DUMBBELL',
     E'Hold the dumbbells at your sides with palms facing each other.\nCurl them up to your shoulders, keeping your palms in the same position.\nLower slowly. Avoid swinging or moving your elbows forward.'),
    -- 43. Incline Dumbbell Curl
    ('e0000000-0000-4000-8000-000000000043', 'Incline Dumbbell Curl', 'BICEPS', ARRAY[]::varchar[], 'DUMBBELL',
     E'Sit back on an incline bench with your arms hanging straight down.\nCurl the dumbbells up without moving your elbows forward.\nLower to a full stretch. Avoid raising your shoulders off the bench.'),
    -- 44. Preacher Curl
    ('e0000000-0000-4000-8000-000000000044', 'Preacher Curl', 'BICEPS', ARRAY[]::varchar[], 'EZ_BAR',
     E'Sit at the preacher bench with your upper arms resting on the pad.\nCurl the bar up until your forearms are almost vertical.\nLower slowly to nearly straight arms. Avoid dropping the weight at the bottom.'),
    -- 45. Cable Curl
    ('e0000000-0000-4000-8000-000000000045', 'Cable Curl', 'BICEPS', ARRAY['FOREARMS']::varchar[], 'CABLE',
     E'Stand facing a low pulley and hold the bar or handle with your elbows at your sides.\nCurl the handle up toward your shoulders.\nLower slowly. Avoid leaning back or moving your elbows.'),
    -- 46. Concentration Curl
    ('e0000000-0000-4000-8000-000000000046', 'Concentration Curl', 'BICEPS', ARRAY[]::varchar[], 'DUMBBELL',
     E'Sit on a bench with your elbow braced against your inner thigh and a dumbbell in your hand.\nCurl the weight up toward your shoulder.\nLower slowly to a full stretch. Avoid leaning back or swinging.'),
    -- 47. Close-Grip Bench Press
    ('e0000000-0000-4000-8000-000000000047', 'Close-Grip Bench Press', 'TRICEPS', ARRAY['CHEST', 'SHOULDERS']::varchar[], 'BARBELL',
     E'Lie on the bench and grip the bar with your hands about shoulder width apart.\nLower the bar to your lower chest, keeping your elbows close to your body.\nPress up until your arms are straight. Avoid a grip so narrow that your wrists hurt.'),
    -- 48. Triceps Pushdown
    ('e0000000-0000-4000-8000-000000000048', 'Triceps Pushdown', 'TRICEPS', ARRAY[]::varchar[], 'CABLE',
     E'Stand facing a high pulley and hold the bar with your elbows at your sides.\nPush the bar down until your arms are straight.\nReturn slowly until your forearms are just above horizontal. Avoid leaning over the bar or letting your elbows drift forward.'),
    -- 49. Overhead Cable Triceps Extension
    ('e0000000-0000-4000-8000-000000000049', 'Overhead Cable Triceps Extension', 'TRICEPS', ARRAY[]::varchar[], 'CABLE',
     E'Face away from a pulley with a rope overhead and your elbows pointing forward.\nExtend your arms forward and up until they are straight.\nReturn slowly. Avoid flaring your elbows or arching your back.'),
    -- 50. EZ-Bar Skull Crusher
    ('e0000000-0000-4000-8000-000000000050', 'EZ-Bar Skull Crusher', 'TRICEPS', ARRAY[]::varchar[], 'EZ_BAR',
     E'Lie on a bench holding the EZ bar over your chest.\nBend your elbows to lower the bar toward your forehead.\nExtend your arms to return. Avoid letting your elbows flare out.'),
    -- 51. Overhead Dumbbell Triceps Extension
    ('e0000000-0000-4000-8000-000000000051', 'Overhead Dumbbell Triceps Extension', 'TRICEPS', ARRAY[]::varchar[], 'DUMBBELL',
     E'Stand or sit holding one dumbbell overhead with both hands.\nLower it behind your head by bending your elbows.\nExtend your arms to return. Avoid moving your upper arms or arching your back.'),
    -- 52. Dumbbell Kickback
    ('e0000000-0000-4000-8000-000000000052', 'Dumbbell Kickback', 'TRICEPS', ARRAY[]::varchar[], 'DUMBBELL',
     E'Hinge forward with a flat back and your upper arm held against your side.\nExtend your elbow until your arm is straight behind you.\nReturn slowly. Avoid swinging the weight.'),
    -- 53. Bench Dip
    ('e0000000-0000-4000-8000-000000000053', 'Bench Dip', 'TRICEPS', ARRAY['CHEST', 'SHOULDERS']::varchar[], 'BODYWEIGHT',
     E'Sit on the edge of a bench with your hands beside your hips and your legs out in front.\nLower your body by bending your elbows to about 90 degrees.\nPush back up. Avoid dropping so low that your shoulders hurt.'),
    -- 54. Diamond Push-Up
    ('e0000000-0000-4000-8000-000000000054', 'Diamond Push-Up', 'TRICEPS', ARRAY['CHEST']::varchar[], 'BODYWEIGHT',
     E'Start in a push-up position with your hands together under your chest, forming a diamond.\nLower your chest to your hands, keeping your elbows close to your body.\nPush back up. Avoid letting your hips sag.'),
    -- 55. Barbell Wrist Curl
    ('e0000000-0000-4000-8000-000000000055', 'Barbell Wrist Curl', 'FOREARMS', ARRAY[]::varchar[], 'BARBELL',
     E'Sit with your forearms resting on your thighs, palms up, holding the bar.\nCurl your wrists up, then lower the bar slowly.\nKeep your forearms still. Avoid using heavy weight that limits your range of motion.'),
    -- 56. Reverse Barbell Curl
    ('e0000000-0000-4000-8000-000000000056', 'Reverse Barbell Curl', 'FOREARMS', ARRAY['BICEPS']::varchar[], 'BARBELL',
     E'Hold the bar with an overhand grip in front of your thighs.\nCurl the bar to your shoulders while keeping your elbows at your sides.\nLower slowly. Avoid swinging or letting your wrists bend back.'),
    -- 57. Farmer's Carry
    ('e0000000-0000-4000-8000-000000000057', 'Farmer''s Carry', 'FOREARMS', ARRAY['BACK', 'ABS']::varchar[], 'DUMBBELL',
     E'Hold a heavy dumbbell in each hand at your sides.\nWalk with short, steady steps, standing tall.\nKeep your shoulders back and your core braced. Avoid leaning or letting your shoulders round forward.'),
    -- 58. Plank
    ('e0000000-0000-4000-8000-000000000058', 'Plank', 'ABS', ARRAY['OBLIQUES', 'SHOULDERS']::varchar[], 'BODYWEIGHT',
     E'Place your forearms on the floor with elbows under your shoulders.\nKeep your body in a straight line from head to heels.\nBrace your abs and breathe steadily. Avoid sagging or raising your hips.'),
    -- 59. Crunch
    ('e0000000-0000-4000-8000-000000000059', 'Crunch', 'ABS', ARRAY[]::varchar[], 'BODYWEIGHT',
     E'Lie on your back with your knees bent and your hands by your head.\nLift your shoulders off the floor by contracting your abs.\nLower slowly. Avoid pulling on your neck.'),
    -- 60. Hanging Leg Raise
    ('e0000000-0000-4000-8000-000000000060', 'Hanging Leg Raise', 'ABS', ARRAY['OBLIQUES', 'FOREARMS']::varchar[], 'BODYWEIGHT',
     E'Hang from a bar with your arms straight and your shoulders pulled down.\nRaise your legs until they are about parallel to the floor, or higher.\nLower slowly. Avoid swinging your body.'),
    -- 61. Cable Crunch
    ('e0000000-0000-4000-8000-000000000061', 'Cable Crunch', 'ABS', ARRAY[]::varchar[], 'CABLE',
     E'Kneel in front of a high pulley, holding the rope beside your head.\nCurl your torso down, bringing your elbows toward your knees.\nReturn slowly. Avoid pulling with your arms or hips.'),
    -- 62. Ab Wheel Rollout
    ('e0000000-0000-4000-8000-000000000062', 'Ab Wheel Rollout', 'ABS', ARRAY['SHOULDERS', 'BACK']::varchar[], 'OTHER',
     E'Kneel holding the wheel with your hands under your shoulders.\nRoll forward as far as you can while keeping your core tight.\nRoll back to the start. Avoid letting your lower back sag.'),
    -- 63. Dead Bug
    ('e0000000-0000-4000-8000-000000000063', 'Dead Bug', 'ABS', ARRAY[]::varchar[], 'BODYWEIGHT',
     E'Lie on your back with your arms up and your knees bent at 90 degrees above your hips.\nLower the opposite arm and leg toward the floor, keeping your lower back pressed down.\nReturn and switch sides. Avoid arching your lower back.'),
    -- 64. Side Plank
    ('e0000000-0000-4000-8000-000000000064', 'Side Plank', 'OBLIQUES', ARRAY['ABS']::varchar[], 'BODYWEIGHT',
     E'Lie on your side with your forearm under your shoulder and your feet stacked.\nLift your hips to form a straight line from head to feet.\nHold steadily. Avoid letting your hips drop or rotate forward.'),
    -- 65. Russian Twist
    ('e0000000-0000-4000-8000-000000000065', 'Russian Twist', 'OBLIQUES', ARRAY['ABS']::varchar[], 'BODYWEIGHT',
     E'Sit with your knees bent and your torso leaning back slightly.\nRotate your torso from side to side, touching the floor beside each hip.\nKeep your chest lifted. Avoid moving only your arms.'),
    -- 66. Pallof Press
    ('e0000000-0000-4000-8000-000000000066', 'Pallof Press', 'OBLIQUES', ARRAY['ABS']::varchar[], 'CABLE',
     E'Stand sideways to a pulley set at chest height and hold the handle with both hands at your chest.\nPress the handle straight out and hold for a moment without twisting.\nReturn slowly. Avoid letting the cable rotate your torso.'),
    -- 67. Cable Woodchopper
    ('e0000000-0000-4000-8000-000000000067', 'Cable Woodchopper', 'OBLIQUES', ARRAY['ABS', 'SHOULDERS']::varchar[], 'CABLE',
     E'Set a pulley high, stand sideways to it and grip the handle with both hands.\nPull the handle diagonally down across your body, rotating through your torso.\nReturn slowly. Avoid using your arms instead of your torso.'),
    -- 68. Barbell Hip Thrust
    ('e0000000-0000-4000-8000-000000000068', 'Barbell Hip Thrust', 'GLUTES', ARRAY['HAMSTRINGS']::varchar[], 'BARBELL',
     E'Sit against a bench with your upper back on it, feet flat, and the bar across your hips.\nDrive your hips up until your torso is level with the floor.\nLower with control. Avoid arching your lower back at the top.'),
    -- 69. Glute Bridge
    ('e0000000-0000-4000-8000-000000000069', 'Glute Bridge', 'GLUTES', ARRAY['HAMSTRINGS']::varchar[], 'BODYWEIGHT',
     E'Lie on your back with your knees bent and your feet flat.\nPush through your heels to lift your hips until your body is in a straight line.\nSqueeze your glutes at the top, then lower. Avoid arching your lower back.'),
    -- 70. Cable Glute Kickback
    ('e0000000-0000-4000-8000-000000000070', 'Cable Glute Kickback', 'GLUTES', ARRAY['HAMSTRINGS']::varchar[], 'CABLE',
     E'Attach an ankle strap to a low pulley and hold the machine for support.\nKick your leg straight back, squeezing your glute.\nReturn slowly. Avoid arching your lower back.'),
    -- 71. Kettlebell Swing
    ('e0000000-0000-4000-8000-000000000071', 'Kettlebell Swing', 'GLUTES', ARRAY['HAMSTRINGS', 'BACK', 'SHOULDERS']::varchar[], 'KETTLEBELL',
     E'Stand with your feet wider than your shoulders and the kettlebell on the floor in front of you.\nHinge back, swing the kettlebell between your legs, then drive your hips forward to swing it to chest height.\nLet your hips do the work. Avoid lifting with your arms or rounding your back.'),
    -- 72. Barbell Back Squat
    ('e0000000-0000-4000-8000-000000000072', 'Barbell Back Squat', 'QUADRICEPS', ARRAY['GLUTES', 'HAMSTRINGS', 'ADDUCTORS']::varchar[], 'BARBELL',
     E'Place the bar on your upper back, with your feet shoulder width apart.\nSit down and back until your thighs are at least parallel to the floor.\nDrive up through your heels. Avoid letting your knees cave in.'),
    -- 73. Barbell Front Squat
    ('e0000000-0000-4000-8000-000000000073', 'Barbell Front Squat', 'QUADRICEPS', ARRAY['GLUTES', 'ABS']::varchar[], 'BARBELL',
     E'Rest the bar on your front shoulders, with your elbows high.\nSquat down while keeping your torso upright.\nDrive up through your feet. Avoid letting your elbows drop.'),
    -- 74. Goblet Squat
    ('e0000000-0000-4000-8000-000000000074', 'Goblet Squat', 'QUADRICEPS', ARRAY['GLUTES']::varchar[], 'DUMBBELL',
     E'Hold one dumbbell against your chest with both hands.\nSquat down between your knees, keeping your chest tall.\nPush back up through your heels. Avoid rounding your back.'),
    -- 75. Leg Press
    ('e0000000-0000-4000-8000-000000000075', 'Leg Press', 'QUADRICEPS', ARRAY['GLUTES', 'HAMSTRINGS']::varchar[], 'MACHINE',
     E'Sit in the machine with your feet shoulder width apart on the platform.\nLower the platform until your knees are bent to about 90 degrees.\nPress back up without locking your knees. Avoid lifting your hips off the seat.'),
    -- 76. Hack Squat
    ('e0000000-0000-4000-8000-000000000076', 'Hack Squat', 'QUADRICEPS', ARRAY['GLUTES']::varchar[], 'MACHINE',
     E'Set your shoulders under the pads and feet shoulder width apart on the platform.\nLower until your thighs are about parallel to the platform.\nPress back up. Avoid letting your heels lift.'),
    -- 77. Leg Extension
    ('e0000000-0000-4000-8000-000000000077', 'Leg Extension', 'QUADRICEPS', ARRAY[]::varchar[], 'MACHINE',
     E'Sit with the pad on your lower shins and your knees at the edge of the seat.\nExtend your legs until they are straight.\nLower slowly. Avoid swinging or locking out hard.'),
    -- 78. Bulgarian Split Squat
    ('e0000000-0000-4000-8000-000000000078', 'Bulgarian Split Squat', 'QUADRICEPS', ARRAY['GLUTES', 'HAMSTRINGS']::varchar[], 'DUMBBELL',
     E'Place your back foot on a bench behind you and hold a dumbbell in each hand.\nLower your back knee toward the floor.\nPress up through your front foot. Avoid letting your front knee cave in.'),
    -- 79. Dumbbell Walking Lunge
    ('e0000000-0000-4000-8000-000000000079', 'Dumbbell Walking Lunge', 'QUADRICEPS', ARRAY['GLUTES', 'HAMSTRINGS']::varchar[], 'DUMBBELL',
     E'Stand tall holding a dumbbell in each hand.\nStep forward and lower your back knee toward the floor.\nPush off your front foot and step into the next rep. Avoid leaning forward.'),
    -- 80. Dumbbell Step-Up
    ('e0000000-0000-4000-8000-000000000080', 'Dumbbell Step-Up', 'QUADRICEPS', ARRAY['GLUTES']::varchar[], 'DUMBBELL',
     E'Stand in front of a bench with a dumbbell in each hand.\nStep up with one foot and drive through your heel until you stand tall.\nStep down under control. Avoid pushing off your back foot.'),
    -- 81. Smith Machine Squat
    ('e0000000-0000-4000-8000-000000000081', 'Smith Machine Squat', 'QUADRICEPS', ARRAY['GLUTES']::varchar[], 'SMITH_MACHINE',
     E'Set the bar at shoulder height and step under it with your feet slightly in front of the bar.\nUnrack and squat down until your thighs are at least parallel to the floor.\nPress back up. Avoid letting your heels come off the floor.'),
    -- 82. Bodyweight Squat
    ('e0000000-0000-4000-8000-000000000082', 'Bodyweight Squat', 'QUADRICEPS', ARRAY['GLUTES']::varchar[], 'BODYWEIGHT',
     E'Stand with your feet shoulder width apart and your arms in front of you.\nSquat down by pushing your hips back until your thighs are parallel to the floor.\nStand back up through your heels. Avoid letting your knees collapse inward.'),
    -- 83. Romanian Deadlift
    ('e0000000-0000-4000-8000-000000000083', 'Romanian Deadlift', 'HAMSTRINGS', ARRAY['GLUTES', 'BACK']::varchar[], 'BARBELL',
     E'Hold the bar in front of your thighs and hinge your hips back with a soft knee bend.\nLower the bar along your legs until you feel a hamstring stretch.\nDrive your hips forward to stand. Avoid rounding your back.'),
    -- 84. Dumbbell Romanian Deadlift
    ('e0000000-0000-4000-8000-000000000084', 'Dumbbell Romanian Deadlift', 'HAMSTRINGS', ARRAY['GLUTES', 'BACK']::varchar[], 'DUMBBELL',
     E'Hold a dumbbell in each hand in front of your thighs.\nPush your hips back and lower the dumbbells along your legs.\nSqueeze your glutes to stand. Avoid rounding your back.'),
    -- 85. Lying Leg Curl
    ('e0000000-0000-4000-8000-000000000085', 'Lying Leg Curl', 'HAMSTRINGS', ARRAY['CALVES']::varchar[], 'MACHINE',
     E'Lie face down on the machine with the pad above your heels.\nCurl your heels toward your glutes.\nLower slowly. Avoid lifting your hips off the pad.'),
    -- 86. Seated Leg Curl
    ('e0000000-0000-4000-8000-000000000086', 'Seated Leg Curl', 'HAMSTRINGS', ARRAY[]::varchar[], 'MACHINE',
     E'Sit with the pad above your heels and the thigh pad secured.\nCurl your legs down and back as far as you can.\nReturn slowly. Avoid leaning forward.'),
    -- 87. Good Morning
    ('e0000000-0000-4000-8000-000000000087', 'Good Morning', 'HAMSTRINGS', ARRAY['GLUTES', 'BACK']::varchar[], 'BARBELL',
     E'Place the bar on your upper back with your feet shoulder width apart.\nPush your hips back and lower your torso until it is nearly parallel to the floor.\nDrive your hips forward to stand. Avoid rounding your back.'),
    -- 88. Nordic Hamstring Curl
    ('e0000000-0000-4000-8000-000000000088', 'Nordic Hamstring Curl', 'HAMSTRINGS', ARRAY[]::varchar[], 'BODYWEIGHT',
     E'Kneel with your ankles secured and your body straight from knees to head.\nLower your torso forward as slowly as you can.\nUse your hands to catch yourself, then push back up. Avoid bending at the hips.'),
    -- 89. Standing Calf Raise
    ('e0000000-0000-4000-8000-000000000089', 'Standing Calf Raise', 'CALVES', ARRAY[]::varchar[], 'MACHINE',
     E'Stand on the platform with the pads on your shoulders and the balls of your feet on the edge.\nLower your heels as far as you can.\nRise onto your toes. Avoid bending your knees.'),
    -- 90. Seated Calf Raise
    ('e0000000-0000-4000-8000-000000000090', 'Seated Calf Raise', 'CALVES', ARRAY[]::varchar[], 'MACHINE',
     E'Sit with the pad on your thighs and the balls of your feet on the platform.\nLower your heels as far as you can.\nPush up onto your toes. Avoid bouncing at the bottom.'),
    -- 91. Hip Adduction Machine
    ('e0000000-0000-4000-8000-000000000091', 'Hip Adduction Machine', 'ADDUCTORS', ARRAY[]::varchar[], 'MACHINE',
     E'Sit in the machine with the pads on your inner thighs.\nSqueeze your legs together under control.\nOpen slowly. Avoid using momentum.'),
    -- 92. Copenhagen Plank
    ('e0000000-0000-4000-8000-000000000092', 'Copenhagen Plank', 'ADDUCTORS', ARRAY['OBLIQUES']::varchar[], 'BODYWEIGHT',
     E'Lie on your side and place your top leg on a bench with your forearm on the floor.\nLift your hips so your body forms a straight line.\nHold steadily. Avoid letting your hips drop or rotate.'),
    -- 93. Hip Abduction Machine
    ('e0000000-0000-4000-8000-000000000093', 'Hip Abduction Machine', 'ABDUCTORS', ARRAY['GLUTES']::varchar[], 'MACHINE',
     E'Sit in the machine with the pads on the outside of your thighs.\nPush your legs apart until your thighs are wide.\nReturn slowly. Avoid leaning back.'),
    -- 94. Banded Lateral Walk
    ('e0000000-0000-4000-8000-000000000094', 'Banded Lateral Walk', 'ABDUCTORS', ARRAY['GLUTES']::varchar[], 'BAND',
     E'Place a mini band above your knees and stand with your knees slightly bent.\nStep sideways, keeping tension on the band.\nTake the same number of steps in each direction. Avoid letting your knees cave in.'),
    -- 95. Barbell Thruster
    ('e0000000-0000-4000-8000-000000000095', 'Barbell Thruster', 'FULL_BODY', ARRAY['QUADRICEPS', 'SHOULDERS', 'GLUTES']::varchar[], 'BARBELL',
     E'Rest the bar on your front shoulders, with your feet shoulder width apart.\nSquat down, then stand up and press the bar overhead in one motion.\nLower the bar back to your shoulders. Avoid leaning back as you press.'),
    -- 96. Burpee
    ('e0000000-0000-4000-8000-000000000096', 'Burpee', 'FULL_BODY', ARRAY['CHEST', 'QUADRICEPS', 'ABS']::varchar[], 'BODYWEIGHT',
     E'Stand with your feet shoulder width apart.\nDrop into a squat, kick your feet back to a push-up position and lower your chest.\nJump your feet forward and leap up. Avoid sagging your lower back.'),
    -- 97. Kettlebell Clean and Press
    ('e0000000-0000-4000-8000-000000000097', 'Kettlebell Clean and Press', 'FULL_BODY', ARRAY['SHOULDERS', 'GLUTES', 'HAMSTRINGS']::varchar[], 'KETTLEBELL',
     E'Hold the kettlebell by the handle between your legs.\nSwing it up to your shoulder, then press it overhead.\nLower under control and repeat. Avoid using your arms to lift the bell.'),
    -- 98. Power Clean
    ('e0000000-0000-4000-8000-000000000098', 'Power Clean', 'FULL_BODY', ARRAY['HAMSTRINGS', 'GLUTES', 'BACK', 'QUADRICEPS']::varchar[], 'BARBELL',
     E'Stand over the bar with your feet hip width apart and your back flat.\nPull the bar up explosively, then drop under it and catch it on your shoulders.\nStand tall and lower the bar. Avoid pulling with your arms before your hips extend.'),
    -- 99. Sled Push
    ('e0000000-0000-4000-8000-000000000099', 'Sled Push', 'FULL_BODY', ARRAY['QUADRICEPS', 'GLUTES', 'CALVES']::varchar[], 'OTHER',
     E'Load the sled and grip the handles with your arms straight.\nLean forward and push the sled with powerful steps.\nKeep your back flat and drive from your legs. Avoid letting your hips rise too high.'),
    -- 100. Mountain Climber
    ('e0000000-0000-4000-8000-000000000100', 'Mountain Climber', 'FULL_BODY', ARRAY['ABS', 'SHOULDERS', 'QUADRICEPS']::varchar[], 'BODYWEIGHT',
     E'Start in a push-up position with your hands under your shoulders.\nDrive one knee toward your chest, then switch legs quickly.\nKeep your hips low and your core tight. Avoid bouncing your hips high.');
