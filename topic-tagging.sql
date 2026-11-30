-- Optional first-pass topic tagging by keywords. Run ONE subject block at a time.
-- It only tags questions that have no topic yet, and the first matching topic wins.
-- This is a guess. Check the counts at the end of each block and fix any wrong ones in the app.

-- ===== Biology =====
update bank set topic='Genetics and Heredity' where subject='Biology' and topic is null and q ~* 'gene|allele|dominant|recessive|chromosom|heredit|genotype|phenotype|dna|mutation|mendel|inherit';
update bank set topic='Reproduction' where subject='Biology' and topic is null and q ~* 'reproduc|fertili|gamete|pollinat|zygote|ovary|testis|embryo|menstru|placenta|germinat|sperm|ovum';
update bank set topic='Excretion and Homeostasis' where subject='Biology' and topic is null and q ~* 'excret|kidney|nephron|urea|urine|homeosta|osmoregulat|sweat';
update bank set topic='Respiration and Gas Exchange' where subject='Biology' and topic is null and q ~* 'respir|lungs|alveol|breath|stomata|anaerobic|aerobic|gaseous exchange|trachea';
update bank set topic='Transport and Circulation' where subject='Biology' and topic is null and q ~* 'blood|heart|artery|arteries|vein|plasma|xylem|phloem|transpiration|capillar|haemoglobin|circulat';
update bank set topic='Nutrition and Digestion' where subject='Biology' and topic is null and q ~* 'digest|enzyme|amylase|pepsin|villi|ileum|saliva|bile|vitamin|nutrient|balanced diet|stomach|photosynthesis|mineral salt|feeding|carnivor|herbivor';
update bank set topic='Coordination and Behaviour' where subject='Biology' and topic is null and q ~* 'nerve|neuron|hormone|brain|reflex|endocrine|receptor|sense organ|synapse|pituitary|insulin';
update bank set topic='Ecology' where subject='Biology' and topic is null and q ~* 'ecosystem|food chain|food web|habitat|population|ecolog|pollution|conservation|symbio|parasit|biome|niche|succession|soil';
update bank set topic='Evolution and Classification' where subject='Biology' and topic is null and q ~* 'evolut|natural selection|classif|kingdom|species|taxonom|adaptation|phylum|arthropod|mollus|bacteria|virus|fung|algae|lamarck|darwin';
update bank set topic='Cell Biology' where subject='Biology' and topic is null and q ~* 'cell|nucleus|mitochondri|chloroplast|osmosis|diffusion|membrane|organelle|tissue|microscope|cytoplasm';
select topic, count(*) from bank where subject='Biology' group by topic order by 2 desc;

-- ===== Chemistry =====
update bank set topic='Organic Chemistry' where subject='Chemistry' and topic is null and q ~* 'alkane|alkene|alkyne|ethanol|ethanoic|hydrocarbon|polymer|ester|fermentation|homologous|methane|ethene|soap|saponification|alkanol|carboxylic|petroleum|cracking|benzene|organic';
update bank set topic='Electrochemistry and Redox' where subject='Chemistry' and topic is null and q ~* 'electroly|oxidation|reduction|redox|anode|cathode|electrode|faraday|oxidising|reducing agent|electroplat';
update bank set topic='Gas Laws' where subject='Chemistry' and topic is null and q ~* 'boyle|charles|gas law|kelvin|graham|dalton|ideal gas|diffusion of gas|rate of diffusion';
update bank set topic='Mole Concept and Calculations' where subject='Chemistry' and topic is null and q ~* 'mole|molar|avogadro|empirical|percentage by mass|relative atomic|relative molecular|concentration|mass of|volume of|molecular formula|dm3|titration';
update bank set topic='Energy and Rates of Reaction' where subject='Chemistry' and topic is null and q ~* 'exothermic|endothermic|rate of reaction|catalyst|equilibrium|enthalpy|activation energy|le chatelier|heat of|energy change';
update bank set topic='Acids, Bases and Salts' where subject='Chemistry' and topic is null and q ~* 'acid|base|alkali|salt|litmus|neutralis|indicator|buffer|hydroxide|solubility';
update bank set topic='Chemical Bonding' where subject='Chemistry' and topic is null and q ~* 'bond|ionic|covalent|metallic|lattice|tetrahedral|polar|dative|valenc|giant|molecular structure|intermolecular';
update bank set topic='Metals and Industrial Chemistry' where subject='Chemistry' and topic is null and q ~* 'ore|extraction|alloy|rust|corrosion|haber|contact process|ammonia|sulphuric|reactivity|metal|smelt|blast furnace|haematite|industrial|fertiliser|cement|nitric acid|solvay';
update bank set topic='Water, Air and Separation' where subject='Chemistry' and topic is null and q ~* 'distill|filtration|chromatograph|sublimation|hard water|water|air|oxygen|nitrogen|carbon dioxide|pollut|acid rain|separat|crystallis|decant|mixture|solvent|purif';
update bank set topic='Atomic Structure and Periodic Table' where subject='Chemistry' and topic is null and q ~* 'atom|proton|electron|neutron|isotope|periodic|group|noble gas|configuration|element|halogen|alkali metal|nuclear|radioactiv|orbital|shell';
select topic, count(*) from bank where subject='Chemistry' group by topic order by 2 desc;

-- ===== Physics =====
update bank set topic='Atomic and Nuclear Physics' where subject='Physics' and topic is null and q ~* 'radioactiv|nuclear|alpha|beta|gamma|half-life|photoelectric|isotope|decay|x-ray|fission|fusion|photon|threshold frequency|bohr|nucleus';
update bank set topic='Magnetism and Electromagnetism' where subject='Physics' and topic is null and q ~* 'magnet|transformer|generator|induction|solenoid|electromagnet|flux|lenz|faraday|coil|dynamo';
update bank set topic='Light and Optics' where subject='Physics' and topic is null and q ~* 'light|lens|mirror|refract|reflect|focal|image|prism|dispersion|spectrum|optical|critical angle|total internal|colour|shadow|eclipse';
update bank set topic='Waves and Sound' where subject='Physics' and topic is null and q ~* 'wave|frequency|wavelength|amplitude|sound|echo|resonance|vibrat|pitch|loudness|stationary|interference|diffraction|doppler|beats|oscillat|pendulum';
update bank set topic='Electricity' where subject='Physics' and topic is null and q ~* 'current|voltage|resistance|resistor|ohm|circuit|capacitor|charge|electric field|ammeter|voltmeter|emf|potential difference|electrical energy|kilowatt|fuse|electric|cell|battery';
update bank set topic='Heat and Gas Laws' where subject='Physics' and topic is null and q ~* 'heat|temperature|thermal|specific heat|latent|expansion|conduction|convection|radiation|boyle|charles|pressure law|gas law|kelvin|thermometer|calorimeter|evaporat|boiling|melting';
update bank set topic='Gravitation and Pressure' where subject='Physics' and topic is null and q ~* 'gravit|pressure|density|archimedes|upthrust|buoyan|barometer|manometer|hydraulic|fluid|floating|relative density|satellite|orbit';
update bank set topic='Work, Energy and Power' where subject='Physics' and topic is null and q ~* 'work done|energy|power|kinetic|potential|efficiency|machine|pulley|mechanical advantage|velocity ratio|inclined plane|joule|watt';
update bank set topic='Motion and Forces' where subject='Physics' and topic is null and q ~* 'velocity|acceleration|speed|displacement|newton|force|momentum|friction|projectile|inertia|free fall|distance-time|circular motion|centripetal|moment|torque|equilibrium|lever|collision|impulse';
update bank set topic='Measurement and Units' where subject='Physics' and topic is null and q ~* 'unit of|si unit|vernier|micrometer|dimension|measurement|significant figure|scalar|vector|accuracy|base quantit|derived|error';
select topic, count(*) from bank where subject='Physics' group by topic order by 2 desc;

-- ===== Mathematics =====
update bank set topic='Sets and Logic' where subject='Mathematics' and topic is null and q ~* '\y(set|sets|venn|union|intersection|subset|universal)\y|proposition|implication';
update bank set topic='Trigonometry' where subject='Mathematics' and topic is null and q ~* '\y(sin|cos|tan)\y|bearing|elevation|depression|trigonomet';
update bank set topic='Calculus' where subject='Mathematics' and topic is null and q ~* 'differentiat|integrat|derivative|dy/dx|turning point|rate of change|gradient of the curve|stationary point';
update bank set topic='Sequences and Series' where subject='Mathematics' and topic is null and q ~* 'sequence|series|progression|nth term|common difference|common ratio|arithmetic|geometric';
update bank set topic='Matrices and Vectors' where subject='Mathematics' and topic is null and q ~* 'matrix|matrices|determinant|vector|transpose';
update bank set topic='Coordinate Geometry' where subject='Mathematics' and topic is null and q ~* 'coordinate|midpoint|straight line|equation of a line|y-intercept|distance between|gradient|slope';
update bank set topic='Statistics and Probability' where subject='Mathematics' and topic is null and q ~* 'mean|median|mode|probab|histogram|frequency|bar chart|pie chart|standard deviation|variance|data|dice|coin|combination|permutation|arrangement|cumulative|ogive';
update bank set topic='Geometry and Mensuration' where subject='Mathematics' and topic is null and q ~* 'triangle|circle|angle|polygon|area|perimeter|volume|cylinder|cone|sphere|radius|diameter|chord|tangent|arc|sector|rectangle|square|parallel|quadrilateral|prism|pyramid|locus|construction';
update bank set topic='Algebra' where subject='Mathematics' and topic is null and q ~* 'equation|simplif|factoris|expand|quadratic|inequalit|variation|simultaneous|polynomial|solve|expression|subject of|roots|binomial|function|inverse';
update bank set topic='Number and Numeration' where subject='Mathematics' and topic is null and q ~* 'fraction|decimal|percent|ratio|proportion|standard form|significant|base|binary|surd|indices|logarithm|lcm|hcf|prime|approximat|interest|profit|loss|discount|rate|number';
select topic, count(*) from bank where subject='Mathematics' group by topic order by 2 desc;

-- ===== English Language =====
update bank set topic='Oral English' where subject='English Language' and topic is null and q ~* 'stress|vowel|consonant|rhyme|phonetic|pronunc|syllable|emphatic|diphthong|intonation|sound pattern';
update bank set topic='Synonyms and Antonyms' where subject='English Language' and topic is null and q ~* 'synonym|antonym|nearest in meaning|opposite in meaning|most nearly|closest in meaning|same meaning as|opposite of|similar in meaning';
update bank set topic='Comprehension' where subject='English Language' and topic is null and q ~* 'passage|according to the|the author|the writer|paragraph|inferred|tone of|main idea|title of';
update bank set topic='Essay and Letter Writing' where subject='English Language' and topic is null and q ~* 'letter|essay|summary|salutation|informal|formal letter|speech writing|debate';
update bank set topic='Vocabulary and Idioms' where subject='English Language' and topic is null and q ~* 'idiom|proverb|phrasal|figure of speech|metaphor|simile|personification|irony|hyperbole|oxymoron|meaning of the word|underlined word|expression|best completes';
update bank set topic='Sentence Structure and Grammar' where subject='English Language' and topic is null and q ~* 'tense|clause|preposition|pronoun|adverb|adjective|noun|verb|concord|agreement|conjunction|article|passive|active voice|reported speech|direct speech|participle|infinitive|gerund|punctuation|question tag|plural|sentence';
select topic, count(*) from bank where subject='English Language' group by topic order by 2 desc;
