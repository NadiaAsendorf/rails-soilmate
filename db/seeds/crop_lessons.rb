# Learning texts per crop, shown in the "Growing guide" on the planting page. Keys match
# CROP_CATALOG names. Written for beginners growing in pots, boxes and small beds.
# origin: where the crop first comes from
# how_to_sow: how to sow or plant it, step by step, with the tricks that help most
# watering: how much water, when and how
# problems: what usually goes wrong AND how to prevent it (watch_out in crop_guides.rb is the
#           short version used in care tasks and AI prompts)
# companions: good (and bad) neighbours
# in_the_kitchen: how to use the harvest
# preserving: how to keep a big harvest (freezing, drying, pickling...)
CROP_LESSONS = {
  "Basil" => {
    origin: "Tropical Asia and India",
    how_to_sow: "Sow a pinch of seeds on the surface of moist seed compost and press them down lightly: they need light to sprout. Keep the pot warm (20–25 °C) under a clear bag; seedlings appear in 5–10 days. Thin to 3–4 plants per 15 cm pot and only move them outside when nights stay above 12 °C. Once a plant has 3 pairs of leaves, pinch off the top pair: it branches and gets bushy.",
    watering: "Water in the morning, at the base, with water at room temperature. Let the top 1–2 cm dry out before watering again, and empty the saucer after 15 minutes: basil hates cold, wet roots. In a heatwave, pots may need water every day.",
    problems: "Black or brown leaves after a cold night: bring it in when nights drop under 10 °C. Aphids and whitefly under the leaves: wipe or spray them off with water and a drop of soap. Grey mould and damping off (seedlings collapsing): sow thinly, give air and never water over the leaves. Flowers make the leaves bitter: pinch flower buds off as soon as you see them.",
    companions: "Loves growing next to tomatoes and peppers (they like the same warmth and water). Keep it away from rosemary and thyme, which want much drier soil.",
    in_the_kitchen: "Tear the leaves rather than chopping them and add them at the very end of cooking: heat kills the flavour. Classic with tomatoes, mozzarella, pasta and in Thai curries (use Thai basil if you can).",
    preserving: "Basil goes black in the fridge: keep stems in a glass of water on the counter like flowers. For a big harvest, blend leaves with olive oil (or make pesto without cheese) and freeze it in an ice cube tray. Dried basil loses most of its taste."
  },
  "Parsley" => {
    origin: "The eastern Mediterranean",
    how_to_sow: "Soak the seeds in warm water overnight to speed them up, then sow 1 cm deep in a pot at least 20 cm deep (it has a long root). It takes 2–4 weeks to come up, so keep the soil moist and be patient. Thin to 3 plants per pot, about 15 cm apart.",
    watering: "Likes evenly moist soil: water when the top feels dry, about every 2–3 days in summer. Feed with liquid feed once a month in pots: yellowing outer leaves mean it's hungry.",
    problems: "Slow or no germination: soak the seeds and keep them moist the whole time. Yellow leaves: feed it and water more regularly. In its second year it flowers and gets bitter: sow new plants every spring. Carrot flies can attack the roots: grow it in a pot off the ground.",
    companions: "A good neighbour for tomatoes, chives and roses. Doesn't like lettuce or mint in the same pot.",
    in_the_kitchen: "Flat-leaf has more flavour, curly is crunchier and great as a garnish. Use the stems too: chop them finely into sauces, stocks and salsa verde.",
    preserving: "Keep bunches in a glass of water in the fridge with a bag over the top: it stays fresh for a week. Chop and freeze it in a bag or in ice cubes with a little water. Dried parsley keeps but tastes much milder."
  },
  "Chives" => {
    origin: "Europe and Asia, wild in mountain meadows",
    how_to_sow: "Sow a pinch of 10–15 seeds together in small clumps, 1 cm deep, 15 cm apart. Easier: buy one pot from the supermarket or garden centre and split it into 3–4 clumps. It comes back every spring for years.",
    watering: "Keep the soil lightly moist; in pots, water when the top dries out. Cut it back after flowering and feed once in summer for a second flush of leaves.",
    problems: "Thin, weak leaves: the clump is too crowded, so divide it every 2–3 years in spring. Leaves get tough when it flowers: cut flower stems off at the base (or eat the flowers). Rust (orange spots): cut all leaves off, they regrow clean.",
    companions: "Helps carrots, tomatoes and strawberries by keeping aphids and carrot flies away. Keep it apart from beans and peas.",
    in_the_kitchen: "Snip with scissors over scrambled eggs, potatoes, cream cheese and soups, just before serving. The purple flowers are edible and pretty in salads.",
    preserving: "Chives don't dry well. Snip them into small pieces and freeze them in a bag or jar: use straight from the freezer. You can also make chive butter and freeze it in slices."
  },
  "Mint" => {
    origin: "Europe, Asia and North Africa",
    how_to_sow: "Start from a young plant or a cutting: put a 10 cm sprig in a glass of water and it grows roots in about a week. Plant it in its own pot (at least 20 cm wide) because its runners take over everything. Repot or divide it every spring.",
    watering: "Likes moist soil, so water often in summer, even daily in hot weather. It wilts fast when dry but recovers within an hour of watering.",
    problems: "It takes over other plants: always give it its own pot, never plant it straight into a bed. Rust (orange spots under the leaves): cut affected stems to the ground and throw them away, not in the compost. Leggy, sparse plants: cut it back hard by half every few weeks.",
    companions: "Its scent keeps cabbage white butterflies and ants away from neighbouring pots. Just never share a pot.",
    in_the_kitchen: "Fresh mint tea (a handful of sprigs in hot water), mojitos, tabbouleh, peas, yoghurt sauces and fruit salads. The young top leaves taste best.",
    preserving: "Mint dries very well: hang bunches upside down in a dry, airy place for 1–2 weeks, then crumble into a jar for tea all winter. You can also freeze whole leaves in ice cubes for drinks."
  },
  "Coriander" => {
    origin: "The Mediterranean and the Middle East",
    how_to_sow: "Sow straight into its final pot (at least 20 cm deep), 1 cm deep and 5 cm apart: it hates being moved. Crush the round seed gently first so it splits in two; it sprouts faster. Sow a new pot every 3 weeks, because each sowing only gives leaves for a few weeks.",
    watering: "Keep the soil evenly moist: drying out is the main reason it flowers early. Light shade in midsummer helps.",
    problems: "Bolting (it shoots up and flowers instead of making leaves): caused by heat, dry soil and long days, so grow it in spring and autumn, in light shade, and keep it watered. Slow-bolting varieties help. If it flowers anyway, let it: the green seeds are delicious.",
    companions: "Grows well with spinach, lettuce and chervil. Keep it away from fennel.",
    in_the_kitchen: "Leaves for curries, salsas, guacamole, pho and noodle salads; add them at the end. The stems and roots have even more flavour: blend them into curry pastes.",
    preserving: "Leaves don't dry well. Blend them with a little oil and freeze in ice cube trays. Let some plants go to seed: dry the brown seeds and you have your own coriander spice."
  },
  "Dill" => {
    origin: "The Mediterranean and western Asia",
    how_to_sow: "Sow straight into a deep pot or bed, just covered with soil: its long root doesn't like being moved. Sow a little every 3–4 weeks from April to July for a steady supply. Choose a sheltered spot; it's tall and fine.",
    watering: "Water regularly while it's young, then it copes with a bit of dryness. Very dry soil makes it flower fast.",
    problems: "Falls over in wind: stake it or grow it in a sheltered corner. Bolts in heat: sow little and often and keep it moist. Aphids: spray off with water; ladybirds and hoverflies (which dill attracts) usually clear them up.",
    companions: "Attracts hoverflies that eat aphids. Good with lettuce, cucumbers and cabbage; keep it away from carrots and fennel (they cross-pollinate and compete).",
    in_the_kitchen: "Classic with potatoes, cucumber salad, fish, eggs and yoghurt dips. The seeds and flower heads are what gives dill pickles their taste.",
    preserving: "Freeze chopped dill in a bag: it keeps its taste much better than dried. Put a few flower heads in a jar of pickled cucumbers. Dry the seeds for bread and pickles."
  },
  "Thyme" => {
    origin: "The dry hills of the Mediterranean",
    how_to_sow: "Buy a young plant: the seeds are tiny and slow. Plant it in a pot with a drainage hole, filled with compost mixed with a third of grit or sand. The sunniest spot you have, the better it tastes.",
    watering: "Water little: let the soil dry out between waterings, and never let the pot stand in water. In winter, water only once or twice a month. No need to feed.",
    problems: "Rotting roots from too much water is its main enemy: gritty soil, a drainage hole and no saucer full of water. Woody, bare plants: trim it lightly after flowering, but never cut into the bare wood. Replace plants every 3–4 years.",
    companions: "Bees love its flowers. Happy next to rosemary, oregano and sage, which like the same dry conditions; it also helps cabbages by confusing pests.",
    in_the_kitchen: "Strip the leaves off the stem (run your fingers backwards) for roast vegetables, potatoes, soups, stews and tomato sauces. Lemon thyme is lovely with fish and in cakes.",
    preserving: "Thyme dries perfectly: hang small bunches upside down somewhere dry and airy, then strip the leaves into a jar. It keeps its taste for a year."
  },
  "Rosemary" => {
    origin: "The Mediterranean coast (its name means 'dew of the sea')",
    how_to_sow: "Buy a young plant or grow a 10 cm cutting in gritty compost. Use a big pot (at least 30 cm) with a drainage hole and compost mixed with grit. Full sun and shelter from cold winds.",
    watering: "Water only when the soil is dry a few centimetres down. In winter, barely at all. Too much water kills it more often than frost.",
    problems: "Brown needles and dying branches: almost always wet roots, so improve drainage and water less. Hard frost (below about -10 °C) can kill it in a pot: move it against a house wall or wrap the pot in winter. Leggy plants: trim after flowering, never into old bare wood.",
    companions: "Grows well with thyme and sage. Keep it away from thirsty plants like basil and mint.",
    in_the_kitchen: "With roast potatoes, focaccia, lamb, beans and grilled vegetables. Chop it very finely, it's strong. Woody stems make good barbecue skewers.",
    preserving: "You can pick it all year, so there's rarely too much. Dry sprigs hanging upside down, or put a few in a bottle of olive oil (keep it in the fridge and use within a month)."
  },
  "Oregano" => {
    origin: "The mountains of Greece and the Mediterranean",
    how_to_sow: "Sow on the surface of the compost (it needs light) in spring, or start with a young plant. Plant in a sunny spot in well-drained soil; it spreads into a low cushion and comes back every year.",
    watering: "Water when the soil is dry. Like thyme, it prefers too little to too much. More sun and less water means more flavour.",
    problems: "Mild, tasteless leaves: it needs more sun and less water and feed. Rot in wet winters: good drainage and no saucer of water. It gets woody after a few years: cut it back in spring and divide old plants.",
    companions: "A good neighbour for most vegetables; its flowers bring bees and hoverflies.",
    in_the_kitchen: "Pizza, tomato sauce, Greek salad, roast vegetables and grilled halloumi. Dried oregano tastes stronger than fresh.",
    preserving: "Cut stems just before it flowers, when the flavour is strongest, and hang them to dry. Rub the dry leaves off into a jar."
  },
  "Lettuce" => {
    origin: "Egypt and the Middle East, grown for more than 4,000 years",
    how_to_sow: "Sprinkle seeds thinly on moist compost and cover them very lightly: they need light, and they won't sprout above 25 °C, so sow in a cool spot in summer. Thin to 20–25 cm apart, or grow loose-leaf lettuce closer and pick leaves. Sow a short row every 2–3 weeks so you never have too much at once.",
    watering: "Shallow roots, so water little and often, ideally in the morning. Dry soil makes it bitter and makes it bolt (shoot up and flower).",
    problems: "Slugs and snails eat it overnight: check at dusk, use copper tape around pots or beer traps, and keep the area tidy. Bolting in heat: sow in spring and late summer, give it afternoon shade and keep it watered. Aphids in the heart: rinse with water. Grey mould: don't plant too close and water the soil, not the leaves.",
    companions: "Happy between radishes, carrots and chives. Tall tomatoes or beans give it welcome shade in summer.",
    in_the_kitchen: "Pick in the morning when it's crisp, wash it in cold water and spin it dry. Little Gem halves are delicious grilled; outer leaves can go into soups.",
    preserving: "Lettuce doesn't freeze or keep long: that's why sowing little and often matters. Wrapped in a damp tea towel in the fridge it stays crisp for about 5 days."
  },
  "Rocket" => {
    origin: "The Mediterranean",
    how_to_sow: "Sow thinly 1 cm deep in a box or pot, in spring or late summer. It's up in 4–5 days and ready in about a month. Sow a small amount every 3 weeks; autumn sowings are the least peppery and last the longest.",
    watering: "Keep it moist: dry soil makes the leaves extra hot and the plant flowers quickly.",
    problems: "Tiny round holes in the leaves are flea beetles: keep it watered (they love dry soil) and cover with fine mesh in spring. Flowering in summer heat: sow in spring and late summer and give it light shade. Pick often, cutting the leaves 3 cm above the soil, and it regrows 2–3 times.",
    companions: "Grows well with lettuce, spinach and beetroot.",
    in_the_kitchen: "On pizza after baking, in salads with pear and parmesan, stirred into warm pasta or blended into pesto. The white flowers are edible too.",
    preserving: "Best eaten fresh. Too much? Blend it with nuts, oil and cheese into rocket pesto and freeze it in small jars."
  },
  "Baby Spinach" => {
    origin: "Persia (today's Iran)",
    how_to_sow: "Sow 2 cm deep and 5 cm apart in cool weather: early spring or from mid-August. It bolts in heat and long days, so summer sowings rarely work. Pick baby leaves after 4–6 weeks.",
    watering: "Keep the soil evenly moist for tender leaves. A dry spell is the quickest way to make it flower.",
    problems: "Bolting (flowering) in late spring: sow early, choose bolt-resistant varieties and keep it moist. Downy mildew (yellow patches, grey fuzz underneath): give space, water the soil only. Slugs: check at dusk.",
    companions: "Good with radishes, peas, strawberries and under taller plants that give some shade.",
    in_the_kitchen: "Raw in salads, or wilted into pasta, curries, omelettes and soups in the last minute. A big bowl shrinks to a spoonful when cooked.",
    preserving: "Blanch 1 minute in boiling water, cool in cold water, squeeze out the water and freeze in portions: perfect for soups and curries."
  },
  "Swiss Chard" => {
    origin: "The Mediterranean, a cousin of beetroot",
    how_to_sow: "Each 'seed' is a small cluster of seeds: sow them 2 cm deep, 10 cm apart, and thin to the strongest plant every 25 cm. Sow from April to July. One plant gives leaves for months if you keep picking.",
    watering: "Water regularly; it copes with heat better than spinach but gets tough when dry.",
    problems: "Leaf miners (pale tunnels in the leaves): pick off affected leaves. Slugs on young plants: check at dusk. Flowering in its second year: pull it out and sow new.",
    companions: "Grows well with onions, lettuce and beans.",
    in_the_kitchen: "Cook the colourful stems a few minutes longer than the leaves. Great in gratins, pies, risotto and stir-fries.",
    preserving: "Blanch the leaves 1–2 minutes and the chopped stems 3 minutes, cool and freeze separately."
  },
  "Kale" => {
    origin: "The eastern Mediterranean, a cousin of wild cabbage",
    how_to_sow: "Sow 1 cm deep in small pots from April to June and plant out when it has 4–5 leaves, about 40 cm apart, in a big pot or bed. Plant it firmly and a bit deeper than it was: it gets top-heavy.",
    watering: "Water regularly in summer and feed once a month. It's very hardy and tastes sweeter after a frost.",
    problems: "Caterpillars of cabbage white butterflies can strip it in days: cover with fine netting from June, and check under the leaves for yellow eggs. Grey cabbage aphids: rinse them off. Pigeons love it in winter: keep netting on.",
    companions: "Herbs like dill, mint and thyme keep cabbage pests away. Keep it away from strawberries.",
    in_the_kitchen: "Remove the tough middle rib. Massage raw leaves with lemon and salt for a salad, bake them into crisps or add to soups and stews.",
    preserving: "Blanch 2 minutes, cool, squeeze and freeze. Kale crisps also keep for a week in an airtight tin."
  },
  "Pak Choi" => {
    origin: "China, grown there for over 1,500 years",
    how_to_sow: "Sow 1 cm deep from mid-July to early September: spring sowings often bolt. Thin to 15–25 cm apart. Baby leaves in 3–4 weeks, whole heads in 6–8 weeks.",
    watering: "Keep it moist all the time; dry spells and heat make it flower.",
    problems: "Bolting: sow after midsummer and keep watered. Flea beetles (tiny holes): keep moist and use fine mesh. Slugs and cabbage caterpillars: check regularly and net it.",
    companions: "Good with lettuce, celery and herbs like dill.",
    in_the_kitchen: "Halve or quarter the heads and stir-fry with garlic, ginger and soy sauce, or add to noodle soups for the last 2 minutes.",
    preserving: "It keeps a week in the fridge. To freeze, blanch 1 minute and cool; it's then best in soups and stir-fries."
  },
  "Microgreens" => {
    origin: "A newer idea: chefs in California made them popular in the 1980s",
    how_to_sow: "Fill a shallow tray with 3 cm of moist compost, sprinkle seeds thickly (they can almost touch), press them down and cover with another tray for 2–3 days in the dark. Then move them to a bright windowsill. Radish, broccoli, mustard, pea and sunflower are easy.",
    watering: "Water from below: pour water into a tray underneath and let the compost soak it up. This keeps the stems dry and upright.",
    problems: "Mould (white fuzz on the soil, not the fine white root hairs): sow less thickly, water from below and give fresh air. Tall, pale and floppy seedlings: they need more light. Use a new tray of compost for each sowing.",
    companions: "Grow alone in their tray.",
    in_the_kitchen: "Cut just above the soil with scissors after 7–14 days. Sprinkle on sandwiches, eggs, soups, tacos and bowls.",
    preserving: "They don't keep or freeze: grow small trays often instead. Uncut, they wait happily on the windowsill for a few days."
  },
  "Garden Cress" => {
    origin: "Western Asia and Egypt",
    how_to_sow: "Sprinkle seeds thickly on damp kitchen paper, cotton wool or compost in a shallow dish. No covering needed. It sprouts in a day or two and is ready in about 10 days.",
    watering: "Keep the paper or compost moist every day; on a sunny windowsill it can dry out within hours.",
    problems: "Mould: don't overwater (moist, not swimming), sow a bit less thickly and give air. Long pale stems: give more light. Bitter taste: pick it younger.",
    companions: "Grows alone in a tray. A fun one to grow with children.",
    in_the_kitchen: "Snip over egg sandwiches, potato salad, cream cheese and soups. Its peppery bite fades when cooked, so add it raw.",
    preserving: "Doesn't keep: sow a small dish every week instead."
  },
  "Pea Shoots" => {
    origin: "Peas come from the Middle East; eating the shoots is a tradition from China",
    how_to_sow: "Soak dried peas (cheap ones from the shop work) overnight, then press them side by side into a tray with 4–5 cm of compost and cover lightly. Ready to cut in 2–3 weeks, at 10–15 cm.",
    watering: "Water every day or two; keep the compost moist, not soggy.",
    problems: "Mould on the seeds: don't keep them too wet and give fresh air. Mice dig up and eat pea seeds: grow them indoors or cover the tray until they sprout. Tough shoots: cut them younger.",
    companions: "Grow alone in a tray, indoors or out.",
    in_the_kitchen: "Sweet and crunchy in salads and sandwiches, or tossed into a stir-fry in the last minute. Cut above the lowest leaf and they often regrow once.",
    preserving: "They keep about 3 days in the fridge in a box with damp kitchen paper. Blend extras into a pea-shoot pesto."
  },
  "Radish" => {
    origin: "Southern Asia, grown in ancient Egypt",
    how_to_sow: "Sow 1 cm deep, one seed every 3–5 cm, in a pot at least 15 cm deep. Ready in 3–4 weeks: sow a small batch every 2 weeks from March to May and again in late summer.",
    watering: "Water evenly: dry soil makes them woody and very hot, and a flood after drought makes them split.",
    problems: "All leaves and no radish: too crowded or too little sun, so thin to 3–5 cm and give sun. Tiny holes in the leaves: flea beetles, keep the soil moist. Woody or hollow: they were left too long, so pick them as soon as they're ready.",
    companions: "Sow between slower crops like carrots or lettuce; they're out before the others need the room.",
    in_the_kitchen: "Raw with butter and salt, sliced into salads and tacos, or roasted (they turn sweet). The leaves can be cooked like spinach.",
    preserving: "Cut off the leaves and keep the radishes in a box with damp paper in the fridge for a week. Quick-pickle slices in vinegar, sugar and salt: ready in an hour, keep for weeks."
  },
  "Carrot" => {
    origin: "Afghanistan, where the first carrots were purple and yellow",
    how_to_sow: "Sow thinly 1 cm deep in loose, stone-free soil, in a pot or bag at least 30 cm deep. Mix the tiny seeds with sand to spread them evenly. Short, round varieties suit pots. Thin to 5 cm apart in the evening.",
    watering: "Keep the soil moist while they sprout (up to 3 weeks), then water deeply once or twice a week.",
    problems: "Carrot fly maggots tunnel into the roots: grow them in a raised pot (the flies stay low), thin in the evening and cover with fine mesh. Forked, twisted roots: stony or heavy soil, so use light compost. Split carrots: uneven watering.",
    companions: "Onions, chives and leeks hide their smell from carrot flies. Radishes mark the row while carrots are slow to come up.",
    in_the_kitchen: "Raw, roasted with honey and thyme, in soups and cakes. Leave the skin on young carrots and just scrub them; the feathery tops make a nice pesto.",
    preserving: "Twist off the leaves and keep them in a bag in the fridge for weeks. Freeze slices after blanching 2 minutes, or pickle them in sticks."
  },
  "Beetroot" => {
    origin: "The Mediterranean coast, from wild sea beet",
    how_to_sow: "Soak seeds for an hour, sow 2 cm deep, 10 cm apart in a pot at least 25 cm deep, from April to July. Each 'seed' gives a few plants: thin to the strongest one.",
    watering: "Water regularly, about twice a week; uneven watering makes the roots woody or split.",
    problems: "Bolting in early spring cold: sow after mid-April or choose bolt-resistant varieties. Woody roots: harvest at tennis-ball size. Birds pull at young leaves: cover with netting at first.",
    companions: "Good with onions, lettuce, cabbages and dwarf beans.",
    in_the_kitchen: "Roast whole in foil, grate raw into salads, blend into a pink hummus or make borscht. The young leaves are lovely in salads, older ones cooked like chard.",
    preserving: "Twist off the leaves (don't cut, or they bleed) and keep roots in the fridge for weeks. Cooked beetroot pickles beautifully in vinegar and freezes well in wedges."
  },
  "Spring Onion" => {
    origin: "Central Asia",
    how_to_sow: "Sow thinly 1 cm deep in rows 10 cm apart, a small batch every 3–4 weeks from March to August. Or regrow shop-bought ones: stand the white root ends in a glass of water.",
    watering: "Keep moist; their roots are short.",
    problems: "Thin, weak plants: too crowded, so thin them by eating the small ones. Onion fly: cover with fine mesh. Rust (orange spots): pick them earlier and give more space.",
    companions: "Keep carrot flies away from carrots. Keep them away from beans and peas.",
    in_the_kitchen: "Raw in salads and on noodles, grilled whole, or in pancakes and omelettes. Use both the green and the white part.",
    preserving: "Slice and freeze them in a bag: use straight from frozen in cooking."
  },
  "Garlic" => {
    origin: "Central Asia",
    how_to_sow: "Split a bulb (buy garlic for planting, not from the supermarket) and push single cloves, pointy end up, 5 cm deep and 15 cm apart in October–November. It needs a cold winter to form bulbs. Ready to lift the next summer.",
    watering: "Water in dry spring weather, then stop once the leaves start turning yellow in early summer.",
    problems: "Rust (orange spots on leaves): give space and don't overfeed; it rarely ruins the bulbs. Rotting cloves: wet, heavy soil, so use a pot or raised bed with good drainage. Small bulbs: planted too late or too much shade.",
    companions: "Good with tomatoes, carrots, roses and fruit. Keep it away from peas and beans.",
    in_the_kitchen: "Harvest when the lower leaves turn yellow. In spring, the curly flower shoots ('scapes') can be stir-fried or made into pesto.",
    preserving: "Dry the bulbs in an airy, shady place for 2–3 weeks, then plait them or keep them in a net: they keep for 6 months. Peeled cloves can be frozen or kept in the fridge under oil for a few days only."
  },
  "Potato (grow bag)" => {
    origin: "The Andes in Peru and Bolivia, 8,000 years ago",
    how_to_sow: "In March, put seed potatoes in an egg box in a light, cool place until they have short green shoots. In April, plant 3–5 in a 40 L grow bag with 15 cm of compost, cover with 10 cm, then keep adding compost as the stems grow until the bag is full.",
    watering: "Water well, especially once flowers appear: that's when the potatoes swell. Grow bags dry out fast in summer.",
    problems: "Blight (brown patches on leaves in warm, wet summers): grow early varieties, which are harvested before blight usually strikes, and cut off and bin affected leaves. Green potatoes are poisonous: keep them covered with compost. Slugs eat holes: harvest on time.",
    companions: "Beans help them. Keep them away from tomatoes (same blight) and squash.",
    in_the_kitchen: "New potatoes need only a short boil, butter, salt and chives. Never eat green potatoes or any part of the plant above ground.",
    preserving: "Dry them for a few hours on the soil, then store them in a paper or hessian bag in a dark, cool place (not the fridge). Early potatoes keep a few weeks, later ones months."
  },
  "Bush Beans" => {
    origin: "Central and South America",
    how_to_sow: "Sow 3 cm deep and 10 cm apart from mid-May, when the soil is warm: cold, wet soil makes seeds rot. A pot 25 cm deep fits 4–5 plants. Sow a second batch in late June for beans into autumn.",
    watering: "Water at the base once flowers appear, more often in hot weather. Dry soil makes flowers drop without forming beans.",
    problems: "Seeds rot: sow when the soil is warm, or pre-sprout them on damp paper. Slugs eat seedlings: protect young plants. Black aphids: rinse them off. Flowers fall without beans: water more regularly in heat.",
    companions: "Beans add nitrogen to the soil: good for lettuce, carrots, cucumbers and potatoes. Keep them away from onions and garlic.",
    in_the_kitchen: "Never eat raw beans: always cook them for at least 10 minutes. Pick them young, before the seeds bulge inside; lovely with butter, garlic and almonds.",
    preserving: "Blanch 3 minutes, cool and freeze. Leave some pods on the plant until dry and rattling: the beans keep for a year as dried beans (soak and cook well before eating)."
  },
  "Climbing Beans" => {
    origin: "Central and South America",
    how_to_sow: "From mid-May, sow 2 seeds 5 cm deep at the foot of each pole, string or trellis (at least 1.8 m high), and keep the strongest. Point the young shoots towards the support: they climb anticlockwise.",
    watering: "Water generously when they flower and form pods, and mist the flowers in very hot weather to help them set.",
    problems: "Flowers dropping: dry roots or heat, so water deeply and mulch. Black aphids on the tips: pinch the tips off. Slugs on seedlings: protect them for the first weeks. Strong wind: tie supports well.",
    companions: "Part of the 'three sisters' with sweetcorn and squash. Good with carrots and cucumbers; keep them away from onions and garlic.",
    in_the_kitchen: "Always cook them well (10 minutes or more). Pick every few days: the more you pick, the more they make.",
    preserving: "Slice, blanch 3 minutes and freeze. Old, stringy pods can be left to dry for dried beans."
  },
  "Sugar Snap Peas" => {
    origin: "The Middle East, one of the oldest crops in the world",
    how_to_sow: "Sow 3 cm deep and 5 cm apart from March, they like it cool. Give them a net or twiggy sticks about 1 m high to climb. Sow again in early summer for a second crop.",
    watering: "Water regularly once they flower; dry soil stops the pods from filling.",
    problems: "Mice dig up the seeds: start them in pots or gutters indoors. Powdery mildew (white dust on leaves) in dry summers: water the roots well and pick off affected leaves. Pigeons: net young plants. Pea moth (maggots in pods): sow early or late.",
    companions: "Good with carrots, radishes, lettuce and spinach. Keep them away from onions and garlic.",
    in_the_kitchen: "Eat the whole pod, raw or stir-fried for 1–2 minutes. Pick them when plump but before the peas get big; many never make it to the kitchen.",
    preserving: "Blanch 1–2 minutes, cool in ice water and freeze flat on a tray before bagging."
  },
  "Broad Beans" => {
    origin: "The Middle East and North Africa",
    how_to_sow: "Sow 5 cm deep and 20 cm apart in early spring, or in November in mild places for an early crop. They're happy in the cold. Support tall varieties with string.",
    watering: "Water when the pods start to form, especially in dry springs.",
    problems: "Black bean aphids crowd the tips in early summer: pinch out the top 10 cm as soon as the first pods form. Chocolate spot (brown spots): give space and air. Mice eat the seeds: sow in pots if they're a problem.",
    companions: "Good with potatoes, lettuce and summer savory (which keeps aphids away).",
    in_the_kitchen: "Pod them, boil 3 minutes, then slip off the grey skins for bright green beans. Lovely with mint, lemon and feta. Very young pods can be eaten whole.",
    preserving: "Blanch the shelled beans 2 minutes, cool and freeze. Dried broad beans make falafel and soups."
  },
  "Cherry Tomato" => {
    origin: "The Andes of South America",
    how_to_sow: "Easiest from young plants (or sow indoors in March at 20 °C). After mid-May, plant them deep, up to the first leaves: they grow extra roots along the buried stem. Use a pot of at least 10–15 L per plant and a stake. On cordon types, pinch out side shoots between the leaves and the main stem every week.",
    watering: "Water deeply and regularly at the base, every day in hot weather for pots. Start feeding with tomato feed every week once the first fruit appears.",
    problems: "Blight (brown leaves and fruit, mostly in wet summers): keep rain off the leaves (a covered balcony is ideal), water the soil not the leaves, and remove affected leaves. Black bottoms on fruit (blossom end rot) and split fruit: uneven watering, so water steadily. Few fruits: give more sun and feed.",
    companions: "Basil, marigolds and chives are good neighbours. Keep them away from potatoes (same blight) and fennel.",
    in_the_kitchen: "Best eaten warm from the plant. Roast with olive oil for sauces, or halve into salads. Never keep tomatoes in the fridge: they lose their taste.",
    preserving: "Freeze whole (the skins slip off when thawed) for sauces, or roast and freeze. Halve and slow-dry them in the oven at 80 °C for 'sun-dried' tomatoes, or bottle a sauce. Green tomatoes at the end of the season ripen indoors next to a banana."
  },
  "Chilli Pepper" => {
    origin: "Mexico and Central America",
    how_to_sow: "Sow indoors in January–March at 22–25 °C (on a warm windowsill or heat mat), or buy young plants. Move outside only after the last frost, in the sunniest, most sheltered spot. A 5 L pot is enough.",
    watering: "Let the soil dry a little between waterings: slight stress makes them hotter. Feed with tomato feed once flowers appear.",
    problems: "Aphids on young plants: rinse off. Flowers dropping: too cold or too dry. Few fruits: not enough sun or warmth, so put them against a warm wall. Bring plants inside in autumn: they can live for years.",
    companions: "Basil and other peppers. Keep them away from fennel.",
    in_the_kitchen: "Wear gloves when cutting hot ones and don't touch your eyes. The seeds and white ribs are the hottest part.",
    preserving: "Thread them on a string and dry them in a warm place, freeze them whole, or make chilli oil or sauce."
  },
  "Sweet Pepper" => {
    origin: "Mexico and Central America",
    how_to_sow: "Buy young plants: they need a long, warm season. Plant after mid-May in a 10 L pot in your sunniest, most sheltered spot, and give a small stake.",
    watering: "Water regularly at the base, more when the fruit grows, and feed with tomato feed every 1–2 weeks once flowers appear.",
    problems: "Slow growth and dropped flowers: too cold, so keep them warm and sheltered. Aphids and spider mites in dry heat: rinse the leaves. Black bottoms on fruit: water more steadily.",
    companions: "Basil, onions and carrots. Keep them away from fennel.",
    in_the_kitchen: "Green peppers are just unripe: leave them and they turn red, orange or yellow and much sweeter. Roast whole until black, peel and dress with olive oil.",
    preserving: "Freeze strips raw, or roast, peel and keep under oil in the fridge for a week. They also dry well in strips."
  },
  "Courgette" => {
    origin: "Squash comes from the Americas; the courgette was bred in Italy",
    how_to_sow: "Sow 2 cm deep on its side in a small pot indoors in April, or plant a young plant after the frosts. One plant needs a big pot (at least 40 L) with rich compost and about 1 m² of space.",
    watering: "Very thirsty: water generously at the base every day or two in summer, never over the leaves. Feed every week once fruit forms.",
    problems: "Powdery mildew (white dust on the leaves) from late summer: water the roots, give air, remove the worst leaves. Small fruits that rot from the tip: poor pollination or too much water, so water the soil only. Slugs on young plants: protect them at first.",
    companions: "Nasturtiums, climbing beans and sweetcorn.",
    in_the_kitchen: "Pick at 15–20 cm, before they turn into marrows. Slice raw into ribbons, grill, roast or add to pasta. The flowers can be stuffed and fried.",
    preserving: "Grate and freeze in portions for soups and cakes, or make courgette chutney or relish. Whole courgettes keep a week in the fridge."
  },
  "Snack Cucumber" => {
    origin: "India, at the foot of the Himalayas",
    how_to_sow: "Sow 2 cm deep in a small pot indoors in late April at 20 °C, or buy young plants. Plant out after mid-May in a 10–15 L pot with a trellis or net to climb.",
    watering: "Keep evenly moist with lukewarm water; cold water and dry spells make them bitter. Feed weekly once fruit appears.",
    problems: "Bitter fruit: stress from drought or cold, so water steadily. Powdery mildew: water the roots, give air. Spider mites in hot, dry air (fine webs): mist the leaves. Slugs on young plants.",
    companions: "Dill, beans, lettuce and sweetcorn. Keep them away from potatoes.",
    in_the_kitchen: "Crunchy straight from the plant, in salads, tzatziki and sandwiches. Pick often and they keep coming.",
    preserving: "Snack cucumbers make perfect pickles: pack them into jars with dill, garlic, vinegar, salt and sugar. Fresh ones keep about a week in the fridge."
  },
  "Aubergine" => {
    origin: "India and Southeast Asia",
    how_to_sow: "Buy young plants and give them your warmest, sunniest, most sheltered spot after mid-May. Use a 10 L pot and a stake. Under 15 °C they stop growing.",
    watering: "Water regularly and feed with tomato feed every 1–2 weeks once flowers appear.",
    problems: "Spider mites and aphids in hot, dry air: mist and rinse the leaves. Flowers dropping: too cold. Few fruits: limit to 4–6 fruits per plant so they grow big.",
    companions: "Beans and basil. They like the same warmth as peppers.",
    in_the_kitchen: "Pick while the skin is shiny: dull skin means it's overripe. Grill, roast or make baba ganoush. Always cook it.",
    preserving: "Grill slices and freeze them, or keep grilled slices in oil with garlic in the fridge for a few days."
  },
  "Strawberries" => {
    origin: "Garden strawberries were born in France in the 1700s, from American wild strawberries",
    how_to_sow: "Plant young plants in spring or late summer, with the crown (where the leaves start) exactly at soil level, 30 cm apart, in a pot, box or hanging basket. Replace plants every 3–4 years with the runners they make.",
    watering: "Water at the base in the morning; wet leaves and fruit go mouldy. Feed with tomato feed every 2 weeks once flowers appear.",
    problems: "Grey mould on the fruit: keep fruit off the soil with straw, water the soil and pick daily. Birds and slugs eat the berries: use netting and grow them in hanging pots. Too many runners: cut them off unless you want new plants.",
    companions: "Chives, lettuce, spinach and borage. Straw under the fruit keeps it clean (that's where the name comes from).",
    in_the_kitchen: "Pick fully red, with the green cap on, in the warm afternoon for the best flavour, and eat the same day. Wash only just before eating.",
    preserving: "Freeze them on a tray before bagging (for smoothies and sauces), or make a quick jam with sugar and lemon."
  },
  "Blueberries" => {
    origin: "North America",
    how_to_sow: "Buy a 2–3 year old bush and plant it in a big pot (at least 40 cm) of ericaceous (acid) compost. Two different varieties side by side give more berries.",
    watering: "Water with rainwater if you can: tap water slowly makes the soil less acidic. Keep the compost moist all summer.",
    problems: "Yellow leaves with green veins: the soil isn't acidic enough, so use rainwater and ericaceous feed. Birds eat the ripe berries: net the bush in summer. Dry pots in summer: water often and mulch.",
    companions: "Other acid-lovers like cranberries and lingonberries, each in its own acid compost.",
    in_the_kitchen: "Pick when they're blue all round and come off easily; they don't ripen after picking. Great on porridge, in muffins and pancakes.",
    preserving: "Freeze them on a tray before bagging: they keep their shape for smoothies and baking. Jam and dried berries work too."
  },
  "Raspberries" => {
    origin: "Wild across Europe and Asia; the Romans grew them",
    how_to_sow: "Plant canes in autumn or early spring, 5 cm deep and 40 cm apart, and cut them down to 25 cm after planting. Autumn-fruiting types are easiest: cut all canes to the ground every February.",
    watering: "Water deeply in dry weather, especially when the fruit forms, and mulch with compost every spring.",
    problems: "Raspberry beetle (maggots in the fruit): pick and destroy affected fruit; autumn types are less bothered. Grey mould in wet weather: give air and pick often. Suckers popping up everywhere: pull them out.",
    companions: "Garlic and marigolds nearby. Keep them away from potatoes and blackberries.",
    in_the_kitchen: "Pick when they slide off the plug easily. Eat fresh, on yoghurt, in cakes and desserts.",
    preserving: "They don't keep in the fridge more than 2 days. Freeze on a tray before bagging, or make jam (raspberries set easily)."
  },
  "Rhubarb" => {
    origin: "China and Siberia, first used as a medicine",
    how_to_sow: "Plant a crown in rich soil in autumn or early spring, with the buds just at the surface, 1 m apart. Don't pick in the first year and pick lightly in the second, so the plant gets strong.",
    watering: "Water in dry spells and give it a bucket of compost every spring.",
    problems: "Flower stalks shoot up: cut them off at the base so the plant puts its energy into stalks. Thin stalks: the crown is old or crowded, so divide it every 5 years. Crown rot in wet soil: plant it slightly raised.",
    companions: "Garlic and onions. Give it lots of room: it's a big plant.",
    in_the_kitchen: "Eat only the stalks: the leaves are poisonous. Pull stalks with a twist rather than cutting, and stop picking in midsummer. Stew with sugar and ginger, or bake in crumbles and cakes.",
    preserving: "Chop and freeze raw: no need to blanch. Rhubarb jam, compote and cordial keep well too."
  },
  "Sweetcorn" => {
    origin: "Mexico, bred from a wild grass 9,000 years ago",
    how_to_sow: "Sow 2 seeds 3 cm deep in deep pots indoors in late April, or outside in late May. Plant in a block of at least 3 × 3, 40 cm apart, not in a line: the wind carries pollen from plant to plant.",
    watering: "Water well when the tassels and silks appear, and in dry weather.",
    problems: "Half-empty cobs: poor pollination, so plant in a block and tap the tassels on a still day. Mice and birds eat the seeds: start them indoors. Badgers and squirrels love the cobs: protect them near harvest time.",
    companions: "Part of the 'three sisters' with climbing beans and squash.",
    in_the_kitchen: "Ready when the silks turn brown and a pierced kernel gives milky juice. Cook within hours: the sugar turns to starch quickly. Boil 5 minutes or grill with butter.",
    preserving: "Blanch whole cobs 5 minutes (or cut the kernels off after blanching), cool and freeze."
  },
  "Oyster Mushrooms" => {
    origin: "Forests all over the world, growing on dead trees",
    how_to_sow: "Start with a grow kit: open it or cut a cross in the bag as the instructions say, keep it at 15–22 °C out of direct sun, and mist it. The first mushrooms appear in 1–2 weeks, and most kits give 2–3 flushes.",
    watering: "Mist 2–3 times a day so the air stays humid; don't pour water onto the block.",
    problems: "Small, dry or cracked mushrooms: the air is too dry, so mist more or put a loose bag over it. Green mould: throw the block away (the kit is finished). Long stems and small caps: they need more fresh air and a bit of light.",
    companions: "Grows alone, indoors, in a shady spot. When the kit is spent, crumble it into your compost or under shrubs.",
    in_the_kitchen: "Twist off whole clusters before the cap edges curl up. Tear them and fry in butter until golden with garlic and parsley. Always cook them.",
    preserving: "They keep 3–4 days in a paper bag in the fridge. Fry and freeze them, or dry them in a low oven for soups."
  }
}.freeze
