import json

# slot: B=breakfast L=lunch D=dinner ; tags: egg dairy gluten fish meat chicken legume veg sweet
# items: (ingredientId, qty in ingredient unit) for the recipe at base `servings`
R = []
def add(id, en, fr, ar, slot, serv, mins, tags, items, en_s, fr_s, ar_s, **kw):
    r = {"id": id, "name": {"en": en, "fr": fr, "ar": ar}, "slot": slot, "servings": serv,
         "minutes": mins, "tags": tags, "items": [{"id": i, "qty": q} for i, q in items],
         "steps": {"en": en_s, "fr": fr_s, "ar": ar_s}}
    r.update(kw); R.append(r)

# ---------------- BREAKFASTS (base 2 servings) ----------------
add("msemen_tea","Msemen & mint tea","Msemen et thé à la menthe","مسمن وأتاي بالنعناع","B",2,35,
 ["gluten"], [("flour",200),("finot",100),("oil_table",30),("margarine",40),("sugar",15),("tea_green",8),("mint",1)],
 ["Mix flours, salt and warm water into a soft dough; rest 20 min.","Stretch oiled balls paper-thin, fold with margarine into squares.","Fry on a hot pan until golden both sides. Serve with sweet mint tea."],
 ["Mélangez les farines, le sel et l'eau tiède en pâte souple; reposez 20 min.","Étalez les boules huilées très fines, pliez en carrés avec la margarine.","Cuisez à la poêle chaude des deux côtés. Servez avec un thé à la menthe sucré."],
 ["اخلط الدقيق والملح والماء الدافئ حتى تحصل على عجينة لينة واتركها ترتاح.","ابسط الكرات بالزيت رقيقة واطوها مربعات وقدمها مع أتاي بالنعناع."])
add("baghrir","Baghrir, honey & butter","Baghrir, miel et beurre","بغرير بالعسل والزبدة","B",2,30,
 ["gluten","dairy","sweet"], [("finot",200),("flour",50),("yeast",5),("honey",40),("butter",30),("sugar",10)],
 ["Blend finot, flour, yeast, sugar and warm water; rest 30 min until bubbly.","Ladle into a cold pan, cook on one side only until holes cover the surface.","Serve warm with melted butter and honey."],
 ["Mixez finot, farine, levure, sucre et eau tiède; reposez 30 min.","Versez une louche dans une poêle froide, cuisez d'un seul côté jusqu'aux trous.","Servez chaud avec beurre fondu et miel."],
 ["اخلط الفينو والدقيق والخميرة والسكر والماء الدافئ واتركه يختمر.","اسكب مغرفة في مقلاة باردة واطبخ من جهة واحدة وقدمه بالزبدة والعسل."])
add("omelette_tomato","Tomato omelette with cumin","Omelette à la tomate et cumin","أومليت بالطماطم والكمون","B",2,15,
 ["egg","veg"], [("eggs",4),("tomato",200),("onion",80),("spice_cumin",2),("oil_table",15)],
 ["Soften onion and tomato in oil with cumin and salt, 6 min.","Beat the eggs, pour over, cover and cook on low until just set.","Serve with khobz and tea."],
 ["Faites revenir oignon et tomate dans l'huile avec cumin et sel, 6 min.","Battez les œufs, versez, couvrez et cuisez à feu doux.","Servez avec du khobz et du thé."],
 ["قلي البصل والطماطم في الزيت مع الكمون والملح.","اخفق البيض واسكبه وغط المقلاة حتى ينضج على نار هادئة وقدمه مع الخبز."])
add("bread_cheese_olives","Bread, cheese & olives","Pain, fromage et olives","خبز وجبن وزيتون","B",2,5,
 ["gluten","dairy"], [("khobz",2),("cheese_portions",4),("olives",60),("tea_green",8),("mint",1),("sugar",15)],
 ["Brew sweet mint tea.","Lay out khobz, cheese portions and olives with a drizzle of olive oil.","No cooking. Eat."],
 ["Préparez un thé à la menthe sucré.","Disposez khobz, fromage et olives avec un filet d'huile d'olive.","Aucune cuisson. À table."],
 ["حضر أتاي بالنعناع.","قدم الخبز والجبن والزيتون مع قليل من زيت الزيتون."])
add("oat_porridge","Oat porridge, dates & cinnamon","Porridge d'avoine, dattes et cannelle","عصيدة الشوفان بالتمر والقرفة","B",2,10,
 ["dairy","sweet"], [("oats",100),("milk_fresh",400),("dates",40),("spice_cinnamon",2),("sugar",10)],
 ["Simmer oats in milk 5 min, stirring.","Stir in chopped dates, cinnamon and sugar.","Rest 2 min and serve warm."],
 ["Faites mijoter l'avoine dans le lait 5 min en remuant.","Ajoutez dattes hachées, cannelle et sucre.","Reposez 2 min et servez chaud."],
 ["اطبخ الشوفان في الحليب 5 دقائق مع التحريك.","أضف التمر المقطع والقرفة والسكر وقدمه ساخنا."])
add("bissara","Bissara (split pea soup)","Bissara (soupe de pois cassés)","بيصارة","B",2,40,
 ["legume","veg"], [("split_peas",200),("garlic",10),("spice_cumin",3),("oil_olive",25),("khobz",2)],
 ["Simmer split peas and garlic in salted water 30 min until they fall apart.","Blend smooth; season with cumin.","Serve with a generous pour of olive oil and khobz. Also a classic light dinner."],
 ["Faites mijoter pois cassés et ail dans l'eau salée 30 min.","Mixez jusqu'à onctuosité; assaisonnez de cumin.","Servez avec un bon filet d'huile d'olive et du khobz."],
 ["اسلق الجلبانة والثوم في ماء مملح 30 دقيقة.","اطحنها ناعمة وأضف الكمون وقدمها بزيت الزيتون والخبز."])
add("eggs_peppers","Scrambled eggs with peppers","Œufs brouillés aux poivrons","بيض مقلي بالفلفل","B",2,15,
 ["egg","veg"], [("eggs",4),("pepper",150),("tomato",120),("oil_table",15),("spice_paprika",2)],
 ["Fry peppers and tomato in oil until soft, 7 min.","Add beaten eggs and paprika; stir gently until creamy.","Serve at once with khobz."],
 ["Faites revenir poivrons et tomate dans l'huile, 7 min.","Ajoutez les œufs battus et le paprika; remuez doucement.","Servez aussitôt avec du khobz."],
 ["قلي الفلفل والطماطم في الزيت حتى يلينا.","أضف البيض المخفوق والتحميرة وحرك بلطف وقدمه مع الخبز."])
add("yogurt_jam","Yogurt, bread & jam","Yaourt, pain et confiture","ياغورت وخبز ومربى","B",2,5,
 ["dairy","gluten","sweet"], [("yogurt",2),("khobz",2),("jam",60),("tea_green",8),("sugar",15),("mint",1)],
 ["Brew mint tea.","Serve yogurt with jam, khobz on the side.","No cooking."],
 ["Préparez le thé à la menthe.","Servez le yaourt avec la confiture, khobz à côté.","Aucune cuisson."],
 ["حضر أتاي بالنعناع.","قدم الياغورت مع المربى والخبز."])

# ---------------- LUNCHES (base 4 servings) ----------------
add("couscous_friday","Friday couscous, beef & vegetables","Couscous du vendredi, bœuf et légumes","كسكس الجمعة باللحم والخضرة","L",4,90,
 ["meat","gluten"], [("couscous",600),("beef",500),("chickpeas",120),("carrot",300),("zucchini",300),("pumpkin",300),("turnip",200),("cabbage",250),("onion",250),("tomato",200),("oil_table",40),("spice_turmeric",3),("spice_ginger",3)],
 ["Brown the beef with onion, spices and oil; cover with water and simmer 45 min with the chickpeas.","Steam the couscous grain three times over the pot, working in salted water and oil between steams.","Add the vegetables for the last 25 min. Mound the grain, arrange meat and vegetables on top, ladle over the broth."],
 ["Faites revenir le bœuf avec oignon, épices et huile; couvrez d'eau, mijotez 45 min avec les pois chiches.","Cuisez le couscous à la vapeur trois fois au-dessus du bouillon, en l'aérant avec eau salée et huile.","Ajoutez les légumes les 25 dernières minutes. Dressez la semoule en dôme, viande et légumes dessus, arrosez de bouillon."],
 ["قلي اللحم مع البصل والتوابل والزيت، غطه بالماء واتركه 45 دقيقة مع الحمص.","فور الكسكس ثلاث مرات فوق القدر مع الماء المملح والزيت وأضف الخضرة في آخر 25 دقيقة وقدمه بالمرق."],
 friday=True)
add("tagine_chicken_lemon","Chicken tagine, lemon & olives","Tajine de poulet au citron et olives","طاجين الدجاج بالليمون والزيتون","L",4,60,
 ["chicken"], [("chicken",1000),("onion",300),("olives",120),("lemon",150),("ginger_fresh",20),("spice_turmeric",3),("oil_table",35),("parsley",1),("garlic",12)],
 ["Marinate the chicken with grated onion, garlic, ginger, turmeric, oil and salt.","Cook covered on low 40 min, turning once, adding a little water.","Add olives and lemon wedges; reduce the sauce 10 min. Serve with khobz."],
 ["Marine le poulet avec oignon râpé, ail, gingembre, curcuma, huile et sel.","Cuisez à couvert à feu doux 40 min en retournant une fois.","Ajoutez olives et quartiers de citron; réduisez la sauce 10 min. Servez avec du khobz."],
 ["تبل الدجاج بالبصل والثوم والزنجبيل والخرقوم والزيت والملح.","اطبخه مغطى على نار هادئة 40 دقيقة وأضف الزيتون والليمون وقلص المرق وقدمه مع الخبز."])
add("tagine_kefta_eggs","Kefta tagine with eggs","Tajine kefta aux œufs","طاجين الكفتة بالبيض","L",4,40,
 ["meat","egg"], [("beef_ground",500),("tomato",600),("eggs",4),("onion",150),("spice_cumin",3),("spice_paprika",3),("oil_table",25),("parsley",1)],
 ["Simmer chopped tomato, onion and spices in oil into a thick sauce, 15 min.","Roll the kefta into small balls with salt and cumin; poach in the sauce 12 min.","Crack the eggs over the top, cover until just set. Serve from the tagine."],
 ["Mijotez tomate, oignon et épices dans l'huile en sauce épaisse, 15 min.","Formez de petites boulettes de kefta salée au cumin; pochez-les dans la sauce 12 min.","Cassez les œufs dessus, couvrez jusqu'à prise. Servez dans le tajine."],
 ["اطبخ الطماطم والبصل والتوابل في الزيت حتى تتكاثف الصلصة.","شكل الكفتة كرات صغيرة واسلقها في الصلصة ثم اكسر البيض فوقها وغطها حتى ينضج."])
add("tagine_beef_prunes","Beef tagine with prunes & almonds","Tajine de bœuf aux pruneaux et amandes","طاجين اللحم بالبرقوق واللوز","L",4,75,
 ["meat","sweet"], [("beef",700),("prunes",150),("almonds",60),("onion",300),("spice_cinnamon",4),("spice_ginger",3),("oil_table",35),("sugar",25),("eggs",2)],
 ["Braise the beef with onion and spices on low about 1 h until tender.","Poach the prunes in a ladle of the sauce with sugar and cinnamon until glossy.","Fry the almonds. Serve the beef crowned with prunes, almonds and halved boiled eggs."],
 ["Braisez le bœuf avec oignon et épices à feu doux environ 1 h.","Pochez les pruneaux dans une louche de sauce avec sucre et cannelle.","Faites dorer les amandes. Servez le bœuf couronné de pruneaux, d'amandes et d'œufs durs."],
 ["اطبخ اللحم مع البصل والتوابل على نار هادئة حتى يلين.","اسلق البرقوق في قليل من المرق مع السكر والقرفة وقدم اللحم مزينا به وباللوز والبيض المسلوق."])
add("lentils_tomato","Lentils with tomato (aadis)","Lentilles à la tomate","عدس بالطماطم","L",4,40,
 ["legume","veg"], [("lentils",400),("tomato",400),("garlic",12),("spice_cumin",3),("oil_olive",30),("parsley",1),("onion",120)],
 ["Simmer lentils in water 20 min; drain half the water.","Add tomato, onion, garlic, cumin and olive oil; simmer 15 min more.","Rest 5 min. Serve with khobz and a green salad."],
 ["Mijotez les lentilles dans l'eau 20 min; égouttez la moitié de l'eau.","Ajoutez tomate, oignon, ail, cumin et huile d'olive; mijotez encore 15 min.","Reposez 5 min. Servez avec khobz et une salade verte."],
 ["اسلق العدس 20 دقيقة ثم أضف الطماطم والبصل والثوم والكمون وزيت الزيتون.","اتركه 15 دقيقة أخرى وقدمه مع الخبز."])
add("loubia","Loubia (white beans in tomato sauce)","Loubia (haricots blancs à la tomate)","لوبيا بالطماطم","L",4,50,
 ["legume","veg"], [("white_beans",400),("tomato",400),("garlic",12),("spice_paprika",3),("spice_cumin",2),("oil_table",30),("parsley",1)],
 ["Soak the beans overnight; boil in fresh water 30 min.","Add tomato, garlic, spices and oil; simmer 20 min until the sauce thickens.","Serve with khobz; better still the next day."],
 ["Trempez les haricots une nuit; faites bouillir dans une eau fraîche 30 min.","Ajoutez tomate, ail, épices et huile; mijotez 20 min.","Servez avec du khobz; encore meilleur le lendemain."],
 ["انقع اللوبيا ليلة كاملة ثم اسلقها 30 دقيقة.","أضف الطماطم والثوم والتوابل والزيت واتركها 20 دقيقة وقدمها مع الخبز."])
add("rfissa","Rfissa (chicken, lentils, msemen)","Rfissa (poulet, lentilles, msemen)","رفيسة بالدجاج والعدس","L",4,80,
 ["chicken","gluten","legume"], [("chicken",900),("lentils",250),("flour",300),("finot",150),("onion",400),("oil_table",50),("spice_ras",4),("spice_turmeric",3),("margarine",40)],
 ["Make msemen dough, cook the sheets and tear them into pieces in a wide dish.","Braise the chicken with onion, lentils and spices in plenty of broth, about 50 min.","Pour chicken and broth over the msemen so it drinks the sauce. Serve communally."],
 ["Préparez des msemen, cuisez-les et déchirez-les dans un grand plat.","Braisez le poulet avec oignon, lentilles et épices dans beaucoup de bouillon, environ 50 min.","Versez poulet et bouillon sur les msemen pour qu'ils absorbent la sauce."],
 ["حضر المسمن وقطعه في صحن واسع.","اطبخ الدجاج مع البصل والعدس والتوابل في مرق وفير 50 دقيقة واسكبه فوق المسمن."])
add("sardines_chermoula","Sardines with chermoula","Sardines à la chermoula","سردين بالشرمولة","L",4,35,
 ["fish"], [("sardines",1000),("parsley",1),("coriander",1),("garlic",12),("spice_cumin",3),("spice_paprika",3),("lemon",100),("flour",60),("oil_table",60)],
 ["Blend herbs, garlic, spices, lemon juice and a little oil into chermoula.","Marinate the sardines 20 min; dust lightly with flour.","Pan-fry 3 min a side. Serve with salad and khobz."],
 ["Mixez herbes, ail, épices, jus de citron et un peu d'huile en chermoula.","Marine les sardines 20 min; farinez légèrement.","Poêlez 3 min par face. Servez avec salade et khobz."],
 ["اخلط الأعشاب والثوم والتوابل وعصير الليمون والزيت شرمولة.","تبل السردين 20 دقيقة ورشه بالدقيق واقله 3 دقائق لكل جهة وقدمه مع السلطة."])
add("pasta_tuna","Pasta with tuna & tomato","Pâtes au thon et à la tomate","معكرونة بالتونة والطماطم","L",4,25,
 ["fish","gluten"], [("pasta",400),("tuna",160),("tomato_passata",400),("garlic",10),("olives",60),("oil_olive",25),("spice_paprika",2)],
 ["Boil the pasta in salted water; keep a cup of the water.","Warm passata with garlic, paprika and olive oil 8 min.","Toss pasta, tuna and olives through the sauce with a splash of pasta water."],
 ["Faites bouillir les pâtes à l'eau salée; gardez une tasse d'eau de cuisson.","Chauffez le coulis avec ail, paprika et huile d'olive 8 min.","Mélangez pâtes, thon et olives dans la sauce avec un peu d'eau de cuisson."],
 ["اسلق المعكرونة في ماء مملح واحتفظ بكأس من ماء السلق.","سخن صلصة الطماطم مع الثوم والتحميرة وزيت الزيتون واخلط المعكرونة والتونة والزيتون فيها."])
add("tagine_vegetable","Vegetable tagine with chickpeas","Tajine de légumes aux pois chiches","طاجين الخضرة بالحمص","L",4,50,
 ["legume","veg"], [("potato",400),("carrot",300),("zucchini",300),("chickpeas",200),("tomato",300),("onion",200),("oil_table",30),("spice_ras",3),("parsley",1)],
 ["Layer onion, then the vegetables in the tagine with chickpeas, spices, oil and a glass of water.","Cook covered on low 40 min without stirring.","Rest 5 min and serve with khobz."],
 ["Disposez oignon puis légumes en couches avec pois chiches, épices, huile et un verre d'eau.","Cuisez à couvert à feu doux 40 min sans remuer.","Reposez 5 min et servez avec du khobz."],
 ["رتب البصل ثم الخضرة طبقات مع الحمص والتوابل والزيت وكأس ماء.","اطبخ مغطى على نار هادئة 40 دقيقة دون تحريك وقدمه مع الخبز."])
add("tagine_beef_greenbeans","Beef & green bean tagine","Tajine de bœuf aux haricots verts","طاجين اللحم باللوبيا الخضراء","L",4,60,
 ["meat"], [("beef",600),("green_beans",500),("tomato",300),("onion",200),("garlic",10),("oil_table",30),("spice_paprika",2)],
 ["Braise beef with onion and garlic 35 min in a little water.","Add green beans and tomato; cook 20 min more until tender.","Reduce the sauce and serve with khobz."],
 ["Braisez le bœuf avec oignon et ail 35 min dans un peu d'eau.","Ajoutez haricots verts et tomate; cuisez encore 20 min.","Réduisez la sauce et servez avec du khobz."],
 ["اطبخ اللحم مع البصل والثوم 35 دقيقة في قليل من الماء.","أضف اللوبيا الخضراء والطماطم واطبخ 20 دقيقة وقدمه مع الخبز."])
add("zaalouk_eggs","Zaalouk with fried eggs","Zaalouk et œufs frits","زعلوك بالبيض المقلي","L",4,35,
 ["egg","veg"], [("eggplant",700),("tomato",500),("garlic",12),("eggs",4),("oil_olive",40),("spice_cumin",3),("spice_paprika",3),("parsley",1)],
 ["Char or boil the eggplant; scoop the flesh.","Mash into simmering tomato, garlic, spices and olive oil; cook down 15 min.","Fry the eggs and lay over the zaalouk. Serve with khobz."],
 ["Grillez ou bouillez l'aubergine; récupérez la chair.","Écrasez-la dans la tomate mijotée avec ail, épices et huile d'olive, 15 min.","Faites frire les œufs et déposez-les sur le zaalouk. Servez avec du khobz."],
 ["اشو الدنجال أو اسلقه وخذ لبه.","اهرسه في الطماطم المطهوة مع الثوم والتوابل وزيت الزيتون واقلي البيض فوقه وقدمه مع الخبز."])
add("rice_chicken","Rice with chicken & peppers","Riz au poulet et poivrons","أرز بالدجاج والفلفل","L",4,45,
 ["chicken"], [("rice",400),("chicken",700),("pepper",300),("onion",200),("spice_turmeric",3),("oil_table",30),("garlic",10)],
 ["Brown the chicken pieces with onion and garlic; add peppers and turmeric.","Add rice and 800 ml water; cover and cook on low 20 min.","Rest 10 min off the heat, fluff and serve."],
 ["Faites dorer le poulet avec oignon et ail; ajoutez poivrons et curcuma.","Ajoutez le riz et 800 ml d'eau; couvrez et cuisez à feu doux 20 min.","Reposez 10 min hors du feu, égrainez et servez."],
 ["حمر الدجاج مع البصل والثوم وأضف الفلفل والخرقوم.","أضف الأرز و800 مل ماء وغطه 20 دقيقة على نار هادئة وقدمه."])
add("tagine_potato","Potato tagine with olives & eggs","Tajine de pommes de terre, olives et œufs","طاجين البطاطس بالزيتون والبيض","L",4,40,
 ["egg","veg"], [("potato",800),("eggs",4),("olives",80),("onion",200),("spice_cumin",3),("spice_turmeric",2),("oil_table",30),("parsley",1)],
 ["Cook potato wedges with onion, spices and oil in a little water, 25 min.","Add olives; crack the eggs over and cover until set.","Scatter parsley and serve with khobz."],
 ["Cuisez les pommes de terre avec oignon, épices et huile dans un peu d'eau, 25 min.","Ajoutez les olives; cassez les œufs dessus et couvrez jusqu'à prise.","Parsemez de persil et servez avec du khobz."],
 ["اطبخ البطاطس مع البصل والتوابل والزيت في قليل من الماء 25 دقيقة.","أضف الزيتون واكسر البيض فوقها وغطها حتى ينضج وقدمه مع الخبز."])
add("tagine_lamb_raisins","Lamb tagine, onions & raisins","Tajine d'agneau aux oignons et raisins","طاجين الغنمي بالبصل والزبيب","L",4,70,
 ["meat","sweet"], [("lamb",700),("onion",500),("raisins",100),("almonds",50),("spice_cinnamon",4),("spice_ginger",3),("oil_table",30),("sugar",20)],
 ["Braise the lamb with a little onion, ginger and oil about 50 min.","Cover with the rest of the sliced onions, raisins, cinnamon and sugar; cook down 20 min until caramelised.","Top with fried almonds and serve."],
 ["Braisez l'agneau avec un peu d'oignon, gingembre et huile environ 50 min.","Couvrez du reste des oignons émincés, raisins, cannelle et sucre; compotez 20 min.","Parsemez d'amandes dorées et servez."],
 ["اطبخ الغنمي مع قليل من البصل والزنجبيل والزيت 50 دقيقة.","غطه بباقي البصل والزبيب والقرفة والسكر حتى يتكرمل وقدمه باللوز المقلي."])

# ---------------- DINNERS (base 4 servings) ----------------
add("harira","Harira","Harira","حريرة","D",4,50,
 ["legume"], [("tomato",600),("lentils",120),("chickpeas",120),("celery",1),("parsley",1),("coriander",1),("flour",40),("beef",120),("spice_ginger",3),("oil_table",20),("khobz",2),("dates",80),("eggs",2)],
 ["Blend tomato, celery and herbs; simmer with lentils, chickpeas, beef and ginger 30 min.","Whisk flour in water (tedouira) and stir in to thicken; simmer 10 min.","Serve with khobz, dates and boiled eggs, the classic way."],
 ["Mixez tomate, céleri et herbes; mijotez avec lentilles, pois chiches, bœuf et gingembre 30 min.","Délayez la farine dans l'eau (tedouira) et incorporez pour lier; mijotez 10 min.","Servez avec khobz, dattes et œufs durs, comme il se doit."],
 ["اطحن الطماطم والكرافس والأعشاب واسلقها مع العدس والحمص واللحم والزنجبيل 30 دقيقة.","اخلط الدقيق في الماء واربط به الحريرة وقدمها مع الخبز والتمر والبيض المسلوق."])
add("chorba","Vermicelli soup (chorba)","Soupe de vermicelle (chorba)","شوربة الشعرية","D",4,30,
 ["gluten"], [("vermicelli",200),("tomato",400),("onion",150),("chicken",200),("parsley",1),("spice_turmeric",2),("oil_table",20)],
 ["Simmer chicken, onion and tomato in 1.2 L water 20 min; shred the chicken.","Add vermicelli and turmeric; cook 8 min.","Serve hot with a squeeze of lemon if you have it."],
 ["Mijotez poulet, oignon et tomate dans 1,2 L d'eau 20 min; effilochez le poulet.","Ajoutez vermicelle et curcuma; cuisez 8 min.","Servez chaude avec un filet de citron si vous en avez."],
 ["اسلق الدجاج والبصل والطماطم في الماء 20 دقيقة وفتت الدجاج.","أضف الشعرية والخرقوم واطبخ 8 دقائق وقدمها ساخنة."])
add("soup_potato_carrot","Potato & carrot soup","Soupe pommes de terre et carottes","شوربة البطاطس والجزر","D",4,30,
 ["veg","dairy"], [("potato",500),("carrot",300),("onion",150),("milk_fresh",250),("butter",25),("spice_cumin",2)],
 ["Boil the vegetables in salted water 20 min.","Blend with milk and butter until silky; season with cumin.","Serve with khobz soldiers."],
 ["Faites bouillir les légumes dans l'eau salée 20 min.","Mixez avec lait et beurre jusqu'à velouté; assaisonnez de cumin.","Servez avec des mouillettes de khobz."],
 ["اسلق الخضرة في ماء مملح 20 دقيقة.","اطحنها مع الحليب والزبدة والكمون وقدمها مع الخبز."])
add("omelette_salad","Omelette & chopped salad","Omelette et salade hachée","أومليت وسلطة","D",4,20,
 ["egg","veg"], [("eggs",8),("cucumber",300),("tomato",300),("lettuce",1),("lemon",80),("onion",100),("oil_olive",25),("khobz",2)],
 ["Chop cucumber, tomato, onion and lettuce; dress with lemon, olive oil and salt.","Cook two large flat omelettes in olive oil.","Serve together with khobz."],
 ["Hachez concombre, tomate, oignon et laitue; assaisonnez de citron, huile d'olive et sel.","Cuisez deux grandes omelettes plates à l'huile d'olive.","Servez ensemble avec du khobz."],
 ["قطع الخيار والطماطم والبصل والخس وتبلها بالليمون وزيت الزيتون والملح.","اطبخ أومليتين كبيرتين وقدمهما مع السلطة والخبز."])
add("lentil_soup","Lentil soup with cumin","Soupe de lentilles au cumin","شوربة العدس بالكمون","D",4,35,
 ["legume","veg"], [("lentils",350),("carrot",150),("onion",150),("spice_cumin",4),("oil_olive",30),("lemon",80),("khobz",2)],
 ["Simmer lentils, carrot and onion 25 min.","Blend half, stir back in; add cumin and olive oil.","Serve with lemon wedges and khobz."],
 ["Mijotez lentilles, carotte et oignon 25 min.","Mixez la moitié, réincorporez; ajoutez cumin et huile d'olive.","Servez avec des quartiers de citron et du khobz."],
 ["اسلق العدس والجزر والبصل 25 دقيقة.","اطحن النصف واخلطه وأضف الكمون وزيت الزيتون وقدمها مع الليمون والخبز."])
add("tuna_potato_salad","Tuna & potato salad","Salade de pommes de terre au thon","سلطة البطاطس بالتونة","D",4,30,
 ["fish","egg"], [("potato",700),("tuna",160),("eggs",4),("onion",120),("olives",60),("lemon",80),("oil_olive",30),("parsley",1)],
 ["Boil potatoes in their skins; peel and cube. Boil the eggs.","Flake the tuna; combine everything with onion, olives, lemon and olive oil.","Chill 15 min if you can wait."],
 ["Faites bouillir les pommes de terre avec la peau; pelez et coupez en dés. Cuisez les œufs durs.","Émiettez le thon; mélangez tout avec oignon, olives, citron et huile d'olive.","Réfrigérez 15 min si vous pouvez attendre."],
 ["اسلق البطاطس بقشرها وقطعها واسلق البيض.","فتت التونة واخلط الكل مع البصل والزيتون والليمون وزيت الزيتون."])
add("seffa","Seffa (sweet couscous with milk)","Seffa (couscous sucré au lait)","سفة بالحليب","D",4,40,
 ["gluten","dairy","sweet"], [("couscous",400),("milk_fresh",500),("sugar",60),("spice_cinnamon",4),("almonds",50),("butter",30),("raisins",60)],
 ["Steam the couscous twice, working in butter and salt.","Warm the milk with sugar; steam the grain a last time over it.","Mound, dust with cinnamon and sugar, crown with fried almonds and raisins."],
 ["Cuisez le couscous à la vapeur deux fois, en incorporant beurre et sel.","Chauffez le lait avec le sucre; passez la semoule une dernière fois à la vapeur.","Dressez en dôme, saupoudrez de cannelle et de sucre, couronnez d'amandes dorées et de raisins."],
 ["فور الكسكس مرتين مع الزبدة والملح.","سخن الحليب بالسكر وفور الكسكس مرة أخيرة وقدمه بالقرفة واللوز والزبيب."])
add("chickpea_soup","Chickpea soup with cumin","Soupe de pois chiches au cumin","شوربة الحمص بالكمون","D",4,45,
 ["legume","veg"], [("chickpeas",350),("garlic",12),("spice_cumin",4),("oil_olive",35),("lemon",80),("khobz",2)],
 ["Soak chickpeas overnight; simmer 35 min until tender.","Crush a ladleful back in to thicken; add garlic, cumin and olive oil.","Serve with lemon and khobz."],
 ["Trempez les pois chiches une nuit; mijotez 35 min.","Écrasez une louche et réincorporez pour lier; ajoutez ail, cumin et huile d'olive.","Servez avec citron et khobz."],
 ["انقع الحمص ليلة واسلقه 35 دقيقة.","اهرس مغرفة وارجعها للقدر وأضف الثوم والكمون وزيت الزيتون وقدمها مع الليمون والخبز."])
add("zaalouk_bread","Zaalouk, bread & cheese","Zaalouk, pain et fromage","زعلوك وخبز وجبن","D",4,30,
 ["veg","dairy"], [("eggplant",700),("tomato",500),("garlic",12),("oil_olive",40),("spice_cumin",3),("spice_paprika",3),("khobz",3),("cheese_edam",120)],
 ["Cook the zaalouk as a thick, spoonable salad, 20 min of mashing and reducing.","Serve warm with khobz and slices of edam.","Light dinner; the cheese carries the protein."],
 ["Cuisez le zaalouk en salade épaisse, 20 min en écrasant et réduisant.","Servez tiède avec khobz et tranches d'edam.","Dîner léger; le fromage apporte les protéines."],
 ["اطبخ الزعلوك حتى يتكاثف 20 دقيقة.","قدمه دافئا مع الخبز وشرائح الجبن الأحمر."])
add("light_lben","Khobz, lben, dates & cheese","Khobz, lben, dattes et fromage","خبز ولبن وتمر وجبن","D",2,5,
 ["dairy","gluten","sweet"], [("khobz",2),("lben",500),("dates",80),("cheese_portions",4),("olives",50)],
 ["Pour the lben cold.","Lay out khobz, dates, cheese and olives.","The no-cook night. Every Moroccan kitchen knows it."],
 ["Versez le lben bien froid.","Disposez khobz, dattes, fromage et olives.","La soirée sans cuisson. Toutes les cuisines marocaines la connaissent."],
 ["اسكب اللبن باردا.","قدم الخبز والتمر والجبن والزيتون. ليلة بدون طبخ."])
add("fish_sardines_salad","Grilled sardines & salad","Sardines grillées et salade","سردين مشوي وسلطة","D",4,25,
 ["fish","veg"], [("sardines",800),("lettuce",1),("tomato",300),("cucumber",250),("onion",100),("lemon",100),("oil_olive",25),("spice_cumin",2),("khobz",2)],
 ["Salt the sardines with cumin; grill or pan-fry 3 min a side.","Chop the salad and dress with lemon and olive oil.","Serve with khobz."],
 ["Salez les sardines au cumin; grillez ou poêlez 3 min par face.","Hachez la salade et assaisonnez de citron et d'huile d'olive.","Servez avec du khobz."],
 ["ملح السردين بالكمون واشوه 3 دقائق لكل جهة.","قطع السلطة وتبلها بالليمون وزيت الزيتون وقدمها مع الخبز."])
add("bissara_dinner","Bissara & boiled eggs","Bissara et œufs durs","بيصارة وبيض مسلوق","D",4,40,
 ["legume","egg","veg"], [("split_peas",350),("eggs",4),("garlic",12),("spice_cumin",4),("oil_olive",40),("khobz",3)],
 ["Cook the bissara thick, 30 min of simmering.","Boil the eggs; halve them over each bowl.","Finish with cumin and a strong pour of olive oil."],
 ["Cuisez la bissara épaisse, 30 min de mijotage.","Faites cuire les œufs durs; coupez-les en deux sur chaque bol.","Finissez avec cumin et un bon filet d'huile d'olive."],
 ["اطبخ البيصارة سميكة 30 دقيقة.","اسلق البيض وقطعه فوق كل صحن وأضف الكمون وزيت الزيتون."])

with open("/home/hatch/workspace/mida/app/assets/seed/recipes.json", "w") as f:
    json.dump({"recipes": R}, f, ensure_ascii=False, indent=1)
from collections import Counter
print(len(R), "recipes:", dict(Counter(r["slot"] for r in R)))
