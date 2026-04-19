package com.medivault.config;

import com.medivault.model.Product;
import com.medivault.model.User;
import com.medivault.repository.ProductRepository;
import com.medivault.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final ProductRepository productRepository;
    private final UserRepository    userRepository;
    private final PasswordEncoder   passwordEncoder;

    @Override
    public void run(String... args) {

        // ── Admin user ──
        String adminEmail = "admin@medivault.in";
        if (!userRepository.existsByEmail(adminEmail)) {
            User admin = User.builder()
                    .name("Admin User")
                    .email(adminEmail)
                    .password(passwordEncoder.encode("Admin@1234"))
                    .role(User.Role.ADMIN)
                    .verified(true)
                    .active(true)
                    .build();
            userRepository.save(admin);
            log.info("Admin created: {}", adminEmail);
        } else {
            User admin = userRepository.findByEmail(adminEmail).get();
            admin.setPassword(passwordEncoder.encode("Admin@1234"));
            admin.setVerified(true);
            admin.setActive(true);
            userRepository.save(admin);
            log.info("Admin refreshed: {}", adminEmail);
        }

        // ── Seed products only if table is empty ──
        if (productRepository.count() == 0) {
            log.info("Seeding products...");
            productRepository.saveAll(buildProducts());
            log.info("Seeded {} products.", productRepository.count());
        }
    }

    // ── Unique Pexels image URLs per product (no repeats) ──
    private List<Product> buildProducts() {
        return List.of(

                // ════════════════════════════════════════
                // HERBAL (40 products)
                // ════════════════════════════════════════
                p("Ashwagandha KSM-66 Extract 500mg","herbal","Standardized 5% withanolides for stress relief, energy and vitality.",349,499.00,"https://images.pexels.com/photos/3683056/pexels-photo-3683056.jpeg?w=400","Best Seller",true,150),
                p("Turmeric Curcumin 95% + BioPerine","herbal","Curcumin with piperine for 20x enhanced bioavailability.",329,449.00,"https://images.pexels.com/photos/2067425/pexels-photo-2067425.jpeg?w=400","Best Seller",true,140),
                p("Triphala Churna 250g","herbal","Ayurvedic digestive tonic with Amalaki, Bibhitaki and Haritaki.",129,179.00,"https://images.pexels.com/photos/6157049/pexels-photo-6157049.jpeg?w=400",null,false,180),
                p("Brahmi Extract 500mg","herbal","Bacopa monnieri for memory, focus and cognitive health.",279,379.00,"https://images.pexels.com/photos/4033148/pexels-photo-4033148.jpeg?w=400","New",true,110),
                p("Moringa Leaf Powder 200g","herbal","92 nutrients, 46 antioxidants. Energy and immunity booster.",199,269.00,"https://images.pexels.com/photos/3879495/pexels-photo-3879495.jpeg?w=400",null,false,160),
                p("Shatavari Root Extract 500mg","herbal","Adaptogen for hormonal balance and reproductive health in women.",299,399.00,"https://images.pexels.com/photos/6157050/pexels-photo-6157050.jpeg?w=400",null,false,95),
                p("Giloy (Guduchi) Tablets 500mg","herbal","Immunomodulator herb for immunity, fever and inflammation.",149,199.00,"https://images.pexels.com/photos/4110255/pexels-photo-4110255.jpeg?w=400","Sale",false,200),
                p("Neem Capsules 500mg","herbal","Pure neem leaf extract for blood purification and skin health.",149,199.00,"https://images.pexels.com/photos/6157048/pexels-photo-6157048.jpeg?w=400",null,false,175),
                p("Tulsi Holy Basil Extract 400mg","herbal","Sacred adaptogen for stress, respiratory health and immunity.",199,259.00,"https://images.pexels.com/photos/4033165/pexels-photo-4033165.jpeg?w=400",null,false,130),
                p("Amla (Indian Gooseberry) Powder 200g","herbal","Richest natural Vitamin C source. Hair, skin and immunity support.",159,219.00,"https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?w=400","New",true,145),
                p("Shankhpushpi Syrup 200ml","herbal","Memory tonic and brain booster. Reduces anxiety and mental fatigue.",189,249.00,"https://images.pexels.com/photos/3683098/pexels-photo-3683098.jpeg?w=400",null,false,90),
                p("Garcinia Cambogia 500mg","herbal","HCA extract for appetite suppression and weight management.",249,329.00,"https://images.pexels.com/photos/3942401/pexels-photo-3942401.jpeg?w=400","Sale",true,110),
                p("Boswellia Serrata 400mg","herbal","Shallaki extract for joint pain, arthritis and inflammation.",279,369.00,"https://images.pexels.com/photos/4386429/pexels-photo-4386429.jpeg?w=400",null,false,85),
                p("Gokshura (Tribulus) Extract 500mg","herbal","Traditional male vitality herb for strength and testosterone support.",299,399.00,"https://images.pexels.com/photos/4033156/pexels-photo-4033156.jpeg?w=400",null,false,120),
                p("Licorice Root (Mulethi) Extract 300mg","herbal","Soothes throat, supports digestion and adrenal function.",169,229.00,"https://images.pexels.com/photos/6157054/pexels-photo-6157054.jpeg?w=400",null,false,95),
                p("Punarnava Extract 400mg","herbal","Kidney tonic herb that supports urinary health and reduces water retention.",219,289.00,"https://images.pexels.com/photos/4386428/pexels-photo-4386428.jpeg?w=400",null,false,70),
                p("Karela (Bitter Melon) Capsules 500mg","herbal","Blood sugar management and liver support with bitter gourd extract.",199,259.00,"https://images.pexels.com/photos/3683060/pexels-photo-3683060.jpeg?w=400","Sale",false,150),
                p("Vijaysar Churna 200g","herbal","Pterocarpus marsupium for blood sugar control and metabolic health.",229,299.00,"https://images.pexels.com/photos/4033175/pexels-photo-4033175.jpeg?w=400",null,false,80),
                p("Haritaki Tablets 500mg","herbal","Digestive rejuvenator for constipation, gut health and detox.",149,199.00,"https://images.pexels.com/photos/6157055/pexels-photo-6157055.jpeg?w=400",null,false,130),
                p("Gudmar (Gymnema) Extract 400mg","herbal","Sugar destroyer herb that reduces sugar cravings and supports insulin.",249,319.00,"https://images.pexels.com/photos/4386467/pexels-photo-4386467.jpeg?w=400",null,false,100),
                p("Vacha (Calamus) Root Powder 100g","herbal","Traditional herb for speech, memory and nervous system health.",179,239.00,"https://images.pexels.com/photos/4033180/pexels-photo-4033180.jpeg?w=400",null,false,60),
                p("Safed Musli Capsules 500mg","herbal","Adaptogen for physical stamina, immunity and reproductive vitality.",349,469.00,"https://images.pexels.com/photos/3683073/pexels-photo-3683073.jpeg?w=400","Best Seller",true,95),
                p("Kutki (Picrorhiza) Extract 300mg","herbal","Liver protective herb with hepatoprotective and immune properties.",249,329.00,"https://images.pexels.com/photos/4110250/pexels-photo-4110250.jpeg?w=400",null,false,65),
                p("Vidari Kanda Extract 400mg","herbal","Rejuvenating Ayurvedic herb for strength, energy and muscle mass.",279,369.00,"https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg?w=400",null,false,70),
                p("Arjuna Bark Extract 500mg","herbal","Heart tonic herb for cardiovascular health, blood pressure and cholesterol.",279,379.00,"https://images.pexels.com/photos/4386430/pexels-photo-4386430.jpeg?w=400","New",true,85),
                p("Dashamoola Tablets 500mg","herbal","Ten root formula for back pain, arthritis and Vata disorders.",199,269.00,"https://images.pexels.com/photos/6157058/pexels-photo-6157058.jpeg?w=400",null,false,75),
                p("Chyawanprash 500g","herbal","Classic Ayurvedic immunity jam with 40+ herbs. For all age groups.",299,399.00,"https://images.pexels.com/photos/4033190/pexels-photo-4033190.jpeg?w=400","Best Seller",true,200),
                p("Manjistha Capsules 500mg","herbal","Blood purifier and lymphatic cleanser for skin and liver health.",199,259.00,"https://images.pexels.com/photos/6157060/pexels-photo-6157060.jpeg?w=400",null,false,90),
                p("Pippali (Long Pepper) Powder 100g","herbal","Bioenhancer and digestive stimulant. Improves nutrient absorption.",129,169.00,"https://images.pexels.com/photos/4386431/pexels-photo-4386431.jpeg?w=400",null,false,110),
                p("Tagar (Indian Valerian) Extract 300mg","herbal","Natural sleep aid and nervine tonic for anxiety and insomnia.",199,269.00,"https://images.pexels.com/photos/3942404/pexels-photo-3942404.jpeg?w=400","Sale",false,85),
                p("Bala (Country Mallow) Extract 400mg","herbal","Strength promoting herb for muscles, nerves and immune system.",229,299.00,"https://images.pexels.com/photos/4033195/pexels-photo-4033195.jpeg?w=400",null,false,60),
                p("Jatamansi Extract 300mg","herbal","Himalayan spikenard for stress relief, hair growth and liver health.",249,329.00,"https://images.pexels.com/photos/6157065/pexels-photo-6157065.jpeg?w=400",null,false,70),
                p("Nirgundi (Vitex Negundo) Tablets 500mg","herbal","Anti-inflammatory herb for pain, swelling and respiratory issues.",169,219.00,"https://images.pexels.com/photos/4386432/pexels-photo-4386432.jpeg?w=400",null,false,80),
                p("Chirata (Swertia) Extract 300mg","herbal","Bitter herb for liver health, blood purification and fever management.",199,259.00,"https://images.pexels.com/photos/4110260/pexels-photo-4110260.jpeg?w=400",null,false,65),
                p("Methi (Fenugreek) Seed Capsules 500mg","herbal","Blood sugar support, lactation aid and cholesterol management.",149,199.00,"https://images.pexels.com/photos/6157068/pexels-photo-6157068.jpeg?w=400","Sale",false,140),
                p("Ajwain (Carom) Seed Extract 300mg","herbal","Digestive carminative for bloating, gas and acidity relief.",129,169.00,"https://images.pexels.com/photos/4033199/pexels-photo-4033199.jpeg?w=400",null,false,120),
                p("Kalonji (Black Seed) Oil 100ml","herbal","Nigella sativa oil with thymoquinone for immunity and inflammation.",399,529.00,"https://images.pexels.com/photos/4386433/pexels-photo-4386433.jpeg?w=400","New",true,75),
                p("Haridra (Turmeric) Ghrita 100g","herbal","Medicated turmeric ghee for anti-inflammatory and joint support.",349,469.00,"https://images.pexels.com/photos/6157070/pexels-photo-6157070.jpeg?w=400",null,false,50),
                p("Punarnava Mandur Tablets","herbal","Classical iron-based Ayurvedic formulation for anaemia and oedema.",199,259.00,"https://images.pexels.com/photos/3683080/pexels-photo-3683080.jpeg?w=400",null,false,60),
                p("Hingvastak Churna 100g","herbal","Classic digestive powder for Vata disorders, bloating and gas.",149,199.00,"https://images.pexels.com/photos/4110265/pexels-photo-4110265.jpeg?w=400",null,false,90),

                // ════════════════════════════════════════
                // VITAMINS (40 products)
                // ════════════════════════════════════════
                p("Vitamin D3 + K2 2000IU Softgels","vitamins","D3 with MK-7 K2 for bone, immune and cardiovascular health.",299,399.00,"https://images.pexels.com/photos/3683088/pexels-photo-3683088.jpeg?w=400","New",true,200),
                p("Biotin 10000mcg Tablets","vitamins","High-potency biotin for hair growth, skin and nail strength.",249,349.00,"https://images.pexels.com/photos/3683090/pexels-photo-3683090.jpeg?w=400","Sale",true,175),
                p("Zinc Gluconate 50mg Tablets","vitamins","Essential mineral for immune function and wound healing.",179,229.00,"https://images.pexels.com/photos/3683092/pexels-photo-3683092.jpeg?w=400",null,false,250),
                p("Vitamin C 1000mg with Rose Hips","vitamins","High-dose ascorbic acid with bioflavonoids. Immune booster.",219,299.00,"https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?w=400","Best Seller",true,210),
                p("Magnesium Glycinate 400mg","vitamins","Bioavailable magnesium for sleep quality and muscle relaxation.",359,479.00,"https://images.pexels.com/photos/3683094/pexels-photo-3683094.jpeg?w=400","New",true,95),
                p("Vitamin B12 1500mcg Methylcobalamin","vitamins","Active B12 for nerve health and energy metabolism.",229,299.00,"https://images.pexels.com/photos/3683096/pexels-photo-3683096.jpeg?w=400",null,false,165),
                p("Iron Bisglycinate 25mg","vitamins","Gentle non-constipating iron for anaemia and iron deficiency.",199,249.00,"https://images.pexels.com/photos/3683100/pexels-photo-3683100.jpeg?w=400",null,false,140),
                p("Multivitamin + Multimineral Daily","vitamins","Complete A-Z formula with 23 vitamins and minerals.",349,449.0,"https://images.pexels.com/photos/3683102/pexels-photo-3683102.jpeg?w=400","Best Seller",true,300),
                p("Folate (Methylfolate) 400mcg","vitamins","Active folate for pregnancy and cell division.",189,249.0,"https://images.pexels.com/photos/3683104/pexels-photo-3683104.jpeg?w=400",null,false,120),
                p("Vitamin A Retinol 10000IU","vitamins","Essential for vision, immune function and skin health.",199,259.0,"https://images.pexels.com/photos/3683106/pexels-photo-3683106.jpeg?w=400",null,false,110),
                p("Vitamin E 400IU Mixed Tocopherols","vitamins","Natural antioxidant for skin, heart and immune health.",229,299.0,"https://images.pexels.com/photos/3683108/pexels-photo-3683108.jpeg?w=400",null,false,130),
                p("Vitamin B Complex (B1 B2 B3 B5 B6)","vitamins","Complete B vitamin complex for energy and nerve health.",199,259.0,"https://images.pexels.com/photos/3683110/pexels-photo-3683110.jpeg?w=400",null,false,185),
                p("Vitamin K2 MK-7 100mcg","vitamins","Directs calcium to bones. Cardiovascular and bone protection.",279,369.0,"https://images.pexels.com/photos/3683112/pexels-photo-3683112.jpeg?w=400","New",true,90),
                p("Selenium Yeast 200mcg","vitamins","Antioxidant mineral for thyroid health and immunity.",179,229.0,"https://images.pexels.com/photos/3683114/pexels-photo-3683114.jpeg?w=400",null,false,105),
                p("Chromium Picolinate 200mcg","vitamins","Insulin sensitizer for blood sugar regulation and carb metabolism.",159,209.0,"https://images.pexels.com/photos/3683116/pexels-photo-3683116.jpeg?w=400",null,false,95),
                p("Copper Gluconate 2mg","vitamins","Essential trace mineral for iron metabolism and collagen synthesis.",149,199.0,"https://images.pexels.com/photos/3683118/pexels-photo-3683118.jpeg?w=400",null,false,80),
                p("Manganese Bisglycinate 10mg","vitamins","Bone formation, antioxidant defense and metabolic function.",159,209.0,"https://images.pexels.com/photos/3683120/pexels-photo-3683120.jpeg?w=400",null,false,70),
                p("Iodine (Potassium Iodide) 150mcg","vitamins","Thyroid hormone production and metabolic rate regulation.",149,189.0,"https://images.pexels.com/photos/3683122/pexels-photo-3683122.jpeg?w=400",null,false,115),
                p("Calcium Citrate 500mg + D3","vitamins","Highly absorbable calcium with D3 for strong bones and teeth.",249,329.0,"https://images.pexels.com/photos/3683124/pexels-photo-3683124.jpeg?w=400",null,false,160),
                p("CoQ10 Ubiquinol 100mg","vitamins","Bioactive CoQ10 for cellular energy, heart health and anti-aging.",399,529.0,"https://images.pexels.com/photos/3683126/pexels-photo-3683126.jpeg?w=400","Best Seller",true,85),
                p("Vitamin B1 Thiamine 100mg","vitamins","Nerve function, energy metabolism and carbohydrate processing.",149,189.0,"https://images.pexels.com/photos/3683128/pexels-photo-3683128.jpeg?w=400",null,false,90),
                p("Vitamin B3 Niacin 500mg (Flush-Free)","vitamins","Cholesterol management, skin health and energy production.",179,239.0,"https://images.pexels.com/photos/3683130/pexels-photo-3683130.jpeg?w=400",null,false,80),
                p("Vitamin B5 Pantothenic Acid 500mg","vitamins","Adrenal support, energy metabolism and wound healing.",169,219.0,"https://images.pexels.com/photos/3683132/pexels-photo-3683132.jpeg?w=400",null,false,75),
                p("Vitamin B6 P5P 25mg","vitamins","Active pyridoxal-5-phosphate for PMS, mood and protein metabolism.",189,249.0,"https://images.pexels.com/photos/3683134/pexels-photo-3683134.jpeg?w=400",null,false,95),
                p("Riboflavin (B2) 100mg","vitamins","Energy production, migraine prevention and antioxidant function.",149,189.0,"https://images.pexels.com/photos/3683136/pexels-photo-3683136.jpeg?w=400",null,false,70),
                p("Inositol (Myo-Inositol) 2000mg","vitamins","PCOS support, mental health and insulin sensitivity.",349,459.0,"https://images.pexels.com/photos/3683138/pexels-photo-3683138.jpeg?w=400","New",true,100),
                p("Choline Bitartrate 500mg","vitamins","Liver health, brain function and fat metabolism support.",199,259.0,"https://images.pexels.com/photos/3683140/pexels-photo-3683140.jpeg?w=400",null,false,80),
                p("Alpha Lipoic Acid 600mg","vitamins","Universal antioxidant for nerve health, blood sugar and anti-aging.",299,399.0,"https://images.pexels.com/photos/3683142/pexels-photo-3683142.jpeg?w=400","Sale",true,90),
                p("NAC N-Acetyl Cysteine 600mg","vitamins","Glutathione precursor for liver detox, respiratory and immune health.",279,369.0,"https://images.pexels.com/photos/3683144/pexels-photo-3683144.jpeg?w=400","New",true,75),
                p("Berberine HCl 500mg","vitamins","Blood sugar, cholesterol and gut microbiome regulation.",329,429.0,"https://images.pexels.com/photos/3683146/pexels-photo-3683146.jpeg?w=400","Best Seller",true,110),
                p("Quercetin 500mg with Bromelain","vitamins","Anti-inflammatory flavonoid with enzyme for allergy and immunity.",299,399.0,"https://images.pexels.com/photos/3683148/pexels-photo-3683148.jpeg?w=400",null,false,85),
                p("Resveratrol 500mg","vitamins","Powerful polyphenol from red grapes for anti-aging and heart health.",349,469.0,"https://images.pexels.com/photos/3683150/pexels-photo-3683150.jpeg?w=400","New",true,65),
                p("GABA 500mg","vitamins","Calming neurotransmitter for anxiety reduction and better sleep.",229,299.0,"https://images.pexels.com/photos/3683152/pexels-photo-3683152.jpeg?w=400",null,false,90),
                p("Melatonin 5mg","vitamins","Sleep cycle regulator for insomnia, jet lag and shift work.",149,199.0,"https://images.pexels.com/photos/3683154/pexels-photo-3683154.jpeg?w=400","Sale",false,150),
                p("5-HTP 100mg","vitamins","Serotonin precursor for mood support, sleep and appetite control.",229,299.0,"https://images.pexels.com/photos/3683156/pexels-photo-3683156.jpeg?w=400",null,false,80),
                p("L-Theanine 200mg","vitamins","Calming amino acid for focus, stress relief without drowsiness.",199,259.0,"https://images.pexels.com/photos/3683158/pexels-photo-3683158.jpeg?w=400",null,false,105),
                p("Vitamin C Liposomal 1000mg","vitamins","High-absorption liposomal Vitamin C for superior bioavailability.",549,729.0,"https://images.pexels.com/photos/3683160/pexels-photo-3683160.jpeg?w=400","Best Seller",true,70),
                p("Zinc + Copper Balance 15mg","vitamins","Optimal zinc-copper ratio for immune function and antioxidant activity.",179,239.0,"https://images.pexels.com/photos/3683162/pexels-photo-3683162.jpeg?w=400",null,false,95),
                p("Prenatal Vitamins Complete","vitamins","Comprehensive prenatal formula with DHA, iron, folate and iodine.",499,659.0,"https://images.pexels.com/photos/3683164/pexels-photo-3683164.jpeg?w=400","New",true,85),
                p("Senior Multivitamin 50+ Formula","vitamins","Age-specific formula with higher B12, D3 and joint support nutrients.",399,529.0,"https://images.pexels.com/photos/3683166/pexels-photo-3683166.jpeg?w=400",null,false,75),

                // ════════════════════════════════════════
                // NUTRITION (40 products)
                // ════════════════════════════════════════
                p("Omega-3 Fish Oil 1000mg","nutrition","EPA 180mg + DHA 120mg. Molecularly distilled, mercury-free.",449,599.0,"https://images.pexels.com/photos/8844388/pexels-photo-8844388.jpeg?w=400","Sale",true,120),
                p("Probiotic 10 Billion CFU","nutrition","Multi-strain Lactobacillus & Bifidobacterium for gut health.",399,499.0,"https://images.pexels.com/photos/4386467/pexels-photo-4386467.jpeg?w=400",null,false,80),
                p("Whey Protein Isolate 1kg Unflavored","nutrition","90% protein. Zero sugar, zero fillers. Instantized for smooth mixing.",1499,1999.0,"https://images.pexels.com/photos/3076516/pexels-photo-3076516.jpeg?w=400","Sale",true,45),
                p("Plant-Based Protein Powder 500g","nutrition","Pea + brown rice. 22g protein per serving. Vegan and dairy-free.",899,1199.0,"https://images.pexels.com/photos/3970338/pexels-photo-3970338.jpeg?w=400","New",true,60),
                p("Collagen Peptides Powder 200g","nutrition","Hydrolyzed Type I & III collagen for skin, joints and hair.",649,849.0,"https://images.pexels.com/photos/3865540/pexels-photo-3865540.jpeg?w=400","Best Seller",true,75),
                p("Creatine Monohydrate 250g","nutrition","Micronized creatine for strength, power and muscle recovery.",599,799.0,"https://images.pexels.com/photos/3837781/pexels-photo-3837781.jpeg?w=400",null,false,90),
                p("BCAA 2:1:1 Powder 200g","nutrition","Leucine, Isoleucine, Valine for muscle recovery and protein synthesis.",499,649.0,"https://images.pexels.com/photos/3837786/pexels-photo-3837786.jpeg?w=400","Sale",false,85),
                p("Casein Protein 1kg Chocolate","nutrition","Slow-release micellar casein for overnight muscle repair and growth.",1299,1699.0,"https://images.pexels.com/photos/4397836/pexels-photo-4397836.jpeg?w=400","New",true,40),
                p("Egg White Protein Powder 500g","nutrition","Pure egg albumen protein. Complete amino acid profile. No cholesterol.",899,1199.0,"https://images.pexels.com/photos/4397838/pexels-photo-4397838.jpeg?w=400",null,false,55),
                p("Mass Gainer 3kg Vanilla","nutrition","High-calorie formula with 60g protein and 250g carbs per serving.",2999,3999.0,"https://images.pexels.com/photos/4397840/pexels-photo-4397840.jpeg?w=400","Best Seller",true,25),
                p("Krill Oil 500mg","nutrition","Omega-3 with astaxanthin. Superior absorption vs fish oil.",599,799.0,"https://images.pexels.com/photos/8844392/pexels-photo-8844392.jpeg?w=400","New",true,60),
                p("Flaxseed Oil 1000mg","nutrition","Plant-based ALA omega-3 for heart health and inflammation.",299,399.0,"https://images.pexels.com/photos/8844396/pexels-photo-8844396.jpeg?w=400",null,false,90),
                p("Spirulina Powder 200g","nutrition","Complete protein superfood with iron, B12 and antioxidants.",349,469.0,"https://images.pexels.com/photos/3879484/pexels-photo-3879484.jpeg?w=400","Sale",true,80),
                p("Chlorella Tablets 500mg","nutrition","Detoxifying green algae with chlorophyll and complete protein.",299,399.0,"https://images.pexels.com/photos/3879490/pexels-photo-3879490.jpeg?w=400",null,false,70),
                p("Maca Root Powder 200g","nutrition","Peruvian adaptogen for energy, libido and hormonal balance.",349,459.0,"https://images.pexels.com/photos/3879498/pexels-photo-3879498.jpeg?w=400",null,false,65),
                p("Digestive Enzyme Complex","nutrition","Multi-enzyme formula for better nutrient absorption and digestion.",349,449.0,"https://images.pexels.com/photos/4386466/pexels-photo-4386466.jpeg?w=400","New",true,75),
                p("Probiotic 50 Billion CFU 10 Strains","nutrition","High-potency multi-strain probiotic for serious gut restoration.",699,899.0,"https://images.pexels.com/photos/4386464/pexels-photo-4386464.jpeg?w=400","Best Seller",true,50),
                p("Prebiotic Fiber Inulin 200g","nutrition","Chicory root inulin to feed beneficial gut bacteria.",299,399.0,"https://images.pexels.com/photos/4386462/pexels-photo-4386462.jpeg?w=400",null,false,80),
                p("Glutamine Powder 250g","nutrition","L-Glutamine for gut healing, muscle recovery and immune support.",499,649.0,"https://images.pexels.com/photos/3837790/pexels-photo-3837790.jpeg?w=400",null,false,70),
                p("Beta-Alanine 3200mg","nutrition","Carnosine booster for endurance, reduced fatigue and workout performance.",399,529.0,"https://images.pexels.com/photos/3837795/pexels-photo-3837795.jpeg?w=400","Sale",false,60),
                p("Citrulline Malate 2:1 Powder 200g","nutrition","Pre-workout pump and endurance enhancer. Reduces muscle soreness.",499,649.0,"https://images.pexels.com/photos/3837800/pexels-photo-3837800.jpeg?w=400",null,false,65),
                p("Arginine AKG 3000mg","nutrition","Nitric oxide precursor for blood flow, pump and muscle growth.",449,589.0,"https://images.pexels.com/photos/3837805/pexels-photo-3837805.jpeg?w=400",null,false,55),
                p("Pre-Workout Energy Complex","nutrition","Caffeine + Beta-Alanine + Creatine blend for explosive workouts.",699,899.0,"https://images.pexels.com/photos/3837810/pexels-photo-3837810.jpeg?w=400","Best Seller",true,80),
                p("Post-Workout Recovery Blend","nutrition","Whey + BCAA + Glutamine for optimal recovery and muscle repair.",799,1049.0,"https://images.pexels.com/photos/3837815/pexels-photo-3837815.jpeg?w=400","New",true,50),
                p("Electrolyte Hydration Powder","nutrition","Sodium, potassium, magnesium blend for hydration and performance.",349,449.0,"https://images.pexels.com/photos/3837820/pexels-photo-3837820.jpeg?w=400",null,false,100),
                p("MCT Oil 500ml","nutrition","Medium chain triglycerides for ketogenic diet, energy and fat burn.",699,899.0,"https://images.pexels.com/photos/4397844/pexels-photo-4397844.jpeg?w=400","Sale",true,60),
                p("CLA 1000mg Softgels","nutrition","Conjugated linoleic acid for body composition and fat loss support.",449,589.0,"https://images.pexels.com/photos/4397848/pexels-photo-4397848.jpeg?w=400",null,false,70),
                p("Protein Bar Chocolate Peanut 60g","nutrition","25g protein, 5g sugar. High-protein snack for on-the-go nutrition.",99,129.0,"https://images.pexels.com/photos/4397852/pexels-photo-4397852.jpeg?w=400","Best Seller",true,200),
                p("Greens Superfood Powder 200g","nutrition","25+ vegetables, fruits and algae in one daily serving.",699,899.0,"https://images.pexels.com/photos/3879502/pexels-photo-3879502.jpeg?w=400","New",true,55),
                p("Colostrum Powder 100g","nutrition","Bovine colostrum with immunoglobulins for gut and immune health.",799,1049.0,"https://images.pexels.com/photos/4397856/pexels-photo-4397856.jpeg?w=400",null,false,40),
                p("Bone Broth Protein 300g","nutrition","Hydrolyzed bone broth with collagen, glycine and glucosamine.",699,899.0,"https://images.pexels.com/photos/4397860/pexels-photo-4397860.jpeg?w=400",null,false,45),
                p("Psyllium Husk Powder 200g","nutrition","Soluble fiber for cholesterol, blood sugar and bowel regularity.",199,269.0,"https://images.pexels.com/photos/4386460/pexels-photo-4386460.jpeg?w=400","Sale",false,120),
                p("Digestive Bitters Tincture 50ml","nutrition","Herbal bitters for digestive enzyme stimulation and liver support.",249,329.0,"https://images.pexels.com/photos/4386458/pexels-photo-4386458.jpeg?w=400",null,false,60),
                p("Activated Charcoal Capsules 500mg","nutrition","Detox supplement for gas, bloating and toxin binding.",199,259.0,"https://images.pexels.com/photos/4386456/pexels-photo-4386456.jpeg?w=400",null,false,85),
                p("Lecithin Granules 200g","nutrition","Soy lecithin for liver health, cholesterol and brain function.",299,399.0,"https://images.pexels.com/photos/4397864/pexels-photo-4397864.jpeg?w=400",null,false,65),
                p("Rice Bran Oil 1L","nutrition","Heart-healthy cooking oil rich in oryzanol and vitamin E.",299,389.0,"https://images.pexels.com/photos/4397868/pexels-photo-4397868.jpeg?w=400",null,false,80),
                p("Apple Cider Vinegar Capsules 500mg","nutrition","Acetic acid for blood sugar, weight management and gut health.",199,259.0,"https://images.pexels.com/photos/4397872/pexels-photo-4397872.jpeg?w=400","Sale",false,130),
                p("Wheat Germ Oil Softgels 1000mg","nutrition","Natural vitamin E and octacosanol for endurance and skin health.",249,329.0,"https://images.pexels.com/photos/4397876/pexels-photo-4397876.jpeg?w=400",null,false,70),
                p("Evening Primrose Oil 1000mg","nutrition","GLA-rich oil for hormonal balance, skin health and PMS relief.",349,459.0,"https://images.pexels.com/photos/4397880/pexels-photo-4397880.jpeg?w=400",null,false,75),
                p("Glucosamine + Chondroitin + MSM","nutrition","Joint support triple formula for cartilage repair and mobility.",449,589.0,"https://images.pexels.com/photos/4386454/pexels-photo-4386454.jpeg?w=400","Best Seller",true,90),

                // ════════════════════════════════════════
                // SKINCARE (40 products)
                // ════════════════════════════════════════
                p("Neem Tulsi Face Wash 100ml","skincare","Antibacterial neem and tulsi for acne-prone skin.",149,199.0,"https://images.pexels.com/photos/3762874/pexels-photo-3762874.jpeg?w=400","Herbal",false,300),
                p("Aloe Vera Gel 200g Pure","skincare","Cold-processed aloe vera for soothing, sunburn and hair care.",199,249.0,"https://images.pexels.com/photos/4041392/pexels-photo-4041392.jpeg?w=400","Herbal",false,220),
                p("SPF 50 Sunscreen Lotion 100ml","skincare","Broad spectrum UVA/UVB. Lightweight and water resistant.",249,329.0,"https://images.pexels.com/photos/3762876/pexels-photo-3762876.jpeg?w=400","Best Seller",true,185),
                p("Hyaluronic Acid Serum 30ml","skincare","2% HA with Vitamin B5 for deep hydration and dewy skin.",449,599.0,"https://images.pexels.com/photos/3762878/pexels-photo-3762878.jpeg?w=400","New",true,95),
                p("Salicylic Acid 2% Face Wash 100ml","skincare","BHA exfoliant for blackheads and pore-minimizing.",189,249.0,"https://images.pexels.com/photos/3762880/pexels-photo-3762880.jpeg?w=400",null,false,130),
                p("Kojic Acid + Niacinamide Cream 50g","skincare","Brightening formula for dark spots and hyperpigmentation.",379,499.0,"https://images.pexels.com/photos/4041394/pexels-photo-4041394.jpeg?w=400","Sale",false,70),
                p("Retinol 0.5% Night Cream 50g","skincare","Anti-aging retinol for wrinkles, fine lines and skin renewal.",549,729.0,"https://images.pexels.com/photos/3762882/pexels-photo-3762882.jpeg?w=400","Best Seller",true,80),
                p("Vitamin C Brightening Serum 30ml","skincare","Stable ascorbic acid serum for radiance and dark spot reduction.",499,659.0,"https://images.pexels.com/photos/4041396/pexels-photo-4041396.jpeg?w=400","New",true,90),
                p("Niacinamide 10% + Zinc 1% Serum","skincare","Minimises pores, controls oil and improves uneven skin tone.",399,529.0,"https://images.pexels.com/photos/3762884/pexels-photo-3762884.jpeg?w=400","Best Seller",true,110),
                p("AHA BHA Chemical Exfoliant Peel","skincare","Glycolic and salicylic acid blend for smooth, glowing skin.",449,589.0,"https://images.pexels.com/photos/3762886/pexels-photo-3762886.jpeg?w=400","Sale",true,65),
                p("Ceramide Moisturizer 50ml","skincare","Barrier repair cream with ceramides, hyaluronic acid and niacinamide.",499,659.0,"https://images.pexels.com/photos/3762888/pexels-photo-3762888.jpeg?w=400","New",true,85),
                p("Tea Tree Oil 10ml Pure","skincare","100% pure Melaleuca for acne, fungal infections and wound care.",199,259.0,"https://images.pexels.com/photos/4041398/pexels-photo-4041398.jpeg?w=400",null,false,150),
                p("Rose Water Toner 200ml","skincare","Pure Rosa damascena for pH balance, hydration and freshness.",149,199.0,"https://images.pexels.com/photos/3762890/pexels-photo-3762890.jpeg?w=400","Herbal",false,200),
                p("Charcoal Detox Face Mask 100g","skincare","Activated charcoal with kaolin clay for deep pore cleansing.",249,329.0,"https://images.pexels.com/photos/4041400/pexels-photo-4041400.jpeg?w=400",null,false,120),
                p("Multani Mitti (Fuller's Earth) 200g","skincare","Natural clay for oil control, tan removal and skin brightening.",99,139.0,"https://images.pexels.com/photos/3762892/pexels-photo-3762892.jpeg?w=400","Herbal",false,250),
                p("Under Eye Cream 15ml","skincare","Peptide-rich cream for dark circles, puffiness and fine lines.",349,469.0,"https://images.pexels.com/photos/4041402/pexels-photo-4041402.jpeg?w=400","New",true,75),
                p("Lip Balm SPF 15 Berry 4g","skincare","Moisturizing lip protection with shea butter and SPF.",89,119.0,"https://images.pexels.com/photos/3762894/pexels-photo-3762894.jpeg?w=400",null,false,300),
                p("Body Butter Cocoa & Shea 200g","skincare","Rich body moisturizer for dry skin, stretch marks and softness.",299,399.0,"https://images.pexels.com/photos/4041404/pexels-photo-4041404.jpeg?w=400",null,false,140),
                p("Anti-Dandruff Shampoo 200ml","skincare","Ketoconazole 1% or zinc pyrithione for scalp health.",299,399.0,"https://images.pexels.com/photos/3762896/pexels-photo-3762896.jpeg?w=400","Sale",false,160),
                p("Hair Growth Serum 50ml","skincare","Minoxidil-alternative peptides + biotin for hair regrowth.",699,929.0,"https://images.pexels.com/photos/4041406/pexels-photo-4041406.jpeg?w=400","Best Seller",true,60),
                p("Argan Oil Hair Treatment 100ml","skincare","Moroccan argan oil for frizz control, shine and split ends.",399,529.0,"https://images.pexels.com/photos/3762898/pexels-photo-3762898.jpeg?w=400",null,false,85),
                p("Derma Roller 0.5mm","skincare","Microneedling roller for collagen induction and serum absorption.",349,469.0,"https://images.pexels.com/photos/4041408/pexels-photo-4041408.jpeg?w=400","New",true,50),
                p("Glycerin Moisturizing Lotion 200ml","skincare","Lightweight humectant lotion for all skin types and daily use.",149,199.0,"https://images.pexels.com/photos/3762900/pexels-photo-3762900.jpeg?w=400",null,false,220),
                p("Azelaic Acid 10% Cream 30g","skincare","Gentle acid for rosacea, acne and skin tone evening.",399,529.0,"https://images.pexels.com/photos/4041410/pexels-photo-4041410.jpeg?w=400","New",true,65),
                p("Benzoyl Peroxide 2.5% Gel 30g","skincare","Acne-fighting antibacterial gel that kills P. acnes bacteria.",199,259.0,"https://images.pexels.com/photos/3762902/pexels-photo-3762902.jpeg?w=400",null,false,100),
                p("Zinc Oxide Sunscreen SPF 30","skincare","Mineral sunscreen with non-nano zinc for sensitive skin.",299,399.0,"https://images.pexels.com/photos/3762904/pexels-photo-3762904.jpeg?w=400",null,false,90),
                p("Lactic Acid 5% Toner 100ml","skincare","Gentle AHA exfoliant for smooth texture and brightness.",349,459.0,"https://images.pexels.com/photos/4041412/pexels-photo-4041412.jpeg?w=400","Sale",false,75),
                p("Peptide Eye Serum 15ml","skincare","Matrixyl 3000 and argireline for anti-wrinkle eye treatment.",549,729.0,"https://images.pexels.com/photos/3762906/pexels-photo-3762906.jpeg?w=400","New",true,55),
                p("Snail Mucin Essence 100ml","skincare","Filtered snail secretion for repair, hydration and brightening.",449,589.0,"https://images.pexels.com/photos/4041414/pexels-photo-4041414.jpeg?w=400","Best Seller",true,70),
                p("Centella Asiatica Cream 50ml","skincare","Cica cream for barrier repair, redness and sensitive skin.",399,529.0,"https://images.pexels.com/photos/3762908/pexels-photo-3762908.jpeg?w=400",null,false,80),
                p("Sunflower Seed Oil 100ml","skincare","Lightweight non-comedogenic oil for dry skin and barrier repair.",199,259.0,"https://images.pexels.com/photos/4041416/pexels-photo-4041416.jpeg?w=400",null,false,110),
                p("Foot Cream Urea 25% 75g","skincare","High-strength urea for cracked heels, dry and calloused feet.",249,329.0,"https://images.pexels.com/photos/3762910/pexels-photo-3762910.jpeg?w=400","Sale",false,95),
                p("Hand Cream Intensive 75ml","skincare","Rich moisturizing hand cream with shea butter and glycerin.",149,199.0,"https://images.pexels.com/photos/4041418/pexels-photo-4041418.jpeg?w=400",null,false,180),
                p("Micellar Water 200ml","skincare","Gentle makeup remover and cleanser for all skin types.",179,229.0,"https://images.pexels.com/photos/3762912/pexels-photo-3762912.jpeg?w=400",null,false,165),
                p("Biotin Hair Supplement Gummies","skincare","Delicious biotin gummies for hair and nail growth.",299,399.0,"https://images.pexels.com/photos/4041420/pexels-photo-4041420.jpeg?w=400","Best Seller",true,130),
                p("Stretch Mark Cream 100ml","skincare","Shea butter and hyaluronic acid for stretch mark prevention.",299,399.0,"https://images.pexels.com/photos/3762914/pexels-photo-3762914.jpeg?w=400",null,false,85),
                p("Collagen Face Cream 50g","skincare","Marine collagen cream for plumping, firming and anti-aging.",449,589.0,"https://images.pexels.com/photos/4041422/pexels-photo-4041422.jpeg?w=400","New",true,70),
                p("Pimple Patch Hydrocolloid 36pc","skincare","Invisible blemish patches that absorb oil and flatten pimples.",199,259.0,"https://images.pexels.com/photos/3762916/pexels-photo-3762916.jpeg?w=400","Best Seller",true,200),
                p("Scar Gel Silicone 15g","skincare","Medical-grade silicone gel for scar reduction and smoothing.",399,529.0,"https://images.pexels.com/photos/4041424/pexels-photo-4041424.jpeg?w=400",null,false,60),
                p("Rosehip Seed Oil 30ml","skincare","Vitamin A and C rich oil for scars, anti-aging and brightening.",349,459.0,"https://images.pexels.com/photos/3762918/pexels-photo-3762918.jpeg?w=400","Sale",true,80),

                // ════════════════════════════════════════
                // MEDICINES (40 products)
                // ════════════════════════════════════════
                p("Paracetamol IP 500mg Strip of 10","medicines","Analgesic and antipyretic for fever and pain.",35,55.00,"https://images.pexels.com/photos/4386434/pexels-photo-4386434.jpeg?w=400",null,false,1000),
                p("Cetirizine Hydrochloride 10mg","medicines","Non-drowsy antihistamine for rhinitis and urticaria.",28,55.00,"https://images.pexels.com/photos/4386436/pexels-photo-4386436.jpeg?w=400",null,false,800),
                p("Azithromycin 500mg Pack of 3","medicines","Broad spectrum antibiotic for respiratory infections.",145,185.00,"https://images.pexels.com/photos/4386438/pexels-photo-4386438.jpeg?w=400",null,false,200),
                p("Metformin 500mg Strip of 10","medicines","First-line anti-diabetic for Type 2 diabetes management.",42,55.00,"https://images.pexels.com/photos/4386440/pexels-photo-4386440.jpeg?w=400",null,false,500),
                p("Pantoprazole 40mg Tablets","medicines","PPI for acid reflux, GERD and peptic ulcer.",65,85.00,"https://images.pexels.com/photos/4386442/pexels-photo-4386442.jpeg?w=400",null,false,400),
                p("Levocetirizine 5mg + Montelukast 10mg","medicines","Combination antiallergic for rhinitis and bronchospasm.",89,115.0,"https://images.pexels.com/photos/4386444/pexels-photo-4386444.jpeg?w=400",null,false,300),
                p("ORS Electrolyte Sachets Pack of 10","medicines","WHO rehydration salts for dehydration and diarrhoea.",55,60.0,"https://images.pexels.com/photos/4386446/pexels-photo-4386446.jpeg?w=400",null,false,600),
                p("Ibuprofen 400mg Tablets","medicines","NSAID for pain, inflammation, fever and menstrual cramps.",35,55.00,"https://images.pexels.com/photos/4386448/pexels-photo-4386448.jpeg?w=400",null,false,700),
                p("Amoxicillin 500mg Capsules","medicines","Broad spectrum penicillin antibiotic for bacterial infections.",85,109.0,"https://images.pexels.com/photos/4386450/pexels-photo-4386450.jpeg?w=400",null,false,300),
                p("Omeprazole 20mg Capsules","medicines","PPI for stomach acid reduction, heartburn and ulcers.",55,75.0,"https://images.pexels.com/photos/4386452/pexels-photo-4386452.jpeg?w=400",null,false,450),
                p("Atorvastatin 10mg Tablets","medicines","Statin for cholesterol reduction and cardiovascular risk.",89,119.0,"https://images.pexels.com/photos/3683168/pexels-photo-3683168.jpeg?w=400",null,false,350),
                p("Amlodipine 5mg Tablets","medicines","Calcium channel blocker for hypertension and angina.",45,65.0,"https://images.pexels.com/photos/3683170/pexels-photo-3683170.jpeg?w=400",null,false,400),
                p("Metoprolol Succinate 50mg","medicines","Beta-blocker for blood pressure, angina and heart failure.",75,99.0,"https://images.pexels.com/photos/3683172/pexels-photo-3683172.jpeg?w=400",null,false,300),
                p("Losartan Potassium 50mg","medicines","ARB for hypertension, diabetic nephropathy and heart failure.",69,89.0,"https://images.pexels.com/photos/3683174/pexels-photo-3683174.jpeg?w=400",null,false,320),
                p("Glimepiride 2mg Tablets","medicines","Sulfonylurea for blood sugar control in Type 2 diabetes.",55,75.0,"https://images.pexels.com/photos/3683176/pexels-photo-3683176.jpeg?w=400",null,false,280),
                p("Levothyroxine 50mcg Tablets","medicines","Thyroid hormone replacement for hypothyroidism.",45,65.0,"https://images.pexels.com/photos/3683178/pexels-photo-3683178.jpeg?w=400",null,false,250),
                p("Doxycycline 100mg Capsules","medicines","Tetracycline antibiotic for acne, Lyme disease and infections.",89,119.0,"https://images.pexels.com/photos/3683180/pexels-photo-3683180.jpeg?w=400",null,false,200),
                p("Fluconazole 150mg Single Dose","medicines","Antifungal for vaginal candidiasis and oral thrush.",65,85.0,"https://images.pexels.com/photos/3683182/pexels-photo-3683182.jpeg?w=400",null,false,180),
                p("Clonazepam 0.5mg Tablets","medicines","Benzodiazepine for anxiety disorders and panic attacks.",55,75.0,"https://images.pexels.com/photos/3683184/pexels-photo-3683184.jpeg?w=400",null,false,150),
                p("Sertraline 50mg Tablets","medicines","SSRI antidepressant for depression, OCD and anxiety.",79,105.0,"https://images.pexels.com/photos/3683186/pexels-photo-3683186.jpeg?w=400",null,false,160),
                p("Montelukast 10mg Tablets","medicines","Leukotriene antagonist for asthma and allergic rhinitis.",75,99.0,"https://images.pexels.com/photos/3683188/pexels-photo-3683188.jpeg?w=400",null,false,220),
                p("Salbutamol Inhaler 100mcg","medicines","Bronchodilator for asthma and COPD relief. 200 doses.",189,249.0,"https://images.pexels.com/photos/3825588/pexels-photo-3825588.jpeg?w=400",null,false,120),
                p("Budesonide Nasal Spray 64mcg","medicines","Corticosteroid nasal spray for allergic rhinitis and sinusitis.",249,329.0,"https://images.pexels.com/photos/3825590/pexels-photo-3825590.jpeg?w=400",null,false,100),
                p("Diclofenac Gel 1% 30g","medicines","Topical NSAID for joint pain, sprains and muscle aches.",89,119.0,"https://images.pexels.com/photos/4386468/pexels-photo-4386468.jpeg?w=400",null,false,300),
                p("Betamethasone Cream 0.1% 15g","medicines","Topical steroid for eczema, psoriasis and skin inflammation.",65,85.0,"https://images.pexels.com/photos/4386470/pexels-photo-4386470.jpeg?w=400",null,false,200),
                p("Mupirocin Ointment 2% 5g","medicines","Antibacterial ointment for impetigo, cuts and skin infections.",79,99.0,"https://images.pexels.com/photos/4386472/pexels-photo-4386472.jpeg?w=400",null,false,180),
                p("Clotrimazole Cream 1% 15g","medicines","Antifungal cream for ringworm, athlete's foot and candida.",55,75.0,"https://images.pexels.com/photos/4386474/pexels-photo-4386474.jpeg?w=400",null,false,250),
                p("Permethrin Cream 5% 30g","medicines","Topical scabicide and pediculicide for scabies treatment.",129,169.0,"https://images.pexels.com/photos/4386476/pexels-photo-4386476.jpeg?w=400",null,false,120),
                p("Loperamide 2mg Capsules","medicines","Antidiarrhoeal for acute and traveller's diarrhoea.",35,55.00,"https://images.pexels.com/photos/3683190/pexels-photo-3683190.jpeg?w=400",null,false,400),
                p("Domperidone 10mg Tablets","medicines","Antiemetic and prokinetic for nausea, vomiting and gastroparesis.",39,55.0,"https://images.pexels.com/photos/3683192/pexels-photo-3683192.jpeg?w=400",null,false,350),
                p("Ondansetron 4mg Tablets","medicines","5-HT3 antagonist for chemotherapy-induced and post-op nausea.",89,119.0,"https://images.pexels.com/photos/3683194/pexels-photo-3683194.jpeg?w=400",null,false,180),
                p("Cough Syrup Dextromethorphan 100ml","medicines","Non-narcotic cough suppressant for dry irritating cough.",89,119.0,"https://images.pexels.com/photos/4386478/pexels-photo-4386478.jpeg?w=400",null,false,300),
                p("Ambroxol Expectorant Syrup 100ml","medicines","Mucolytic for productive cough, bronchitis and COPD.",79,105.0,"https://images.pexels.com/photos/4386480/pexels-photo-4386480.jpeg?w=400",null,false,280),
                p("Chlorhexidine Mouthwash 200ml","medicines","Antibacterial oral rinse for gum disease and post-surgery.",99,129.0,"https://images.pexels.com/photos/3786762/pexels-photo-3786762.jpeg?w=400",null,false,200),
                p("Povidone Iodine Solution 100ml","medicines","Broad-spectrum antiseptic for wound care and surgical prep.",89,119.0,"https://images.pexels.com/photos/4386482/pexels-photo-4386482.jpeg?w=400",null,false,250),
                p("Silver Sulfadiazine Cream 1% 25g","medicines","Burn and wound cream with antimicrobial silver sulfadiazine.",129,169.0,"https://images.pexels.com/photos/4386484/pexels-photo-4386484.jpeg?w=400",null,false,100),
                p("Calcium Carbonate + D3 Tablets","medicines","Antacid and calcium supplement for heartburn and bone health.",55,75.0,"https://images.pexels.com/photos/3683196/pexels-photo-3683196.jpeg?w=400",null,false,400),
                p("Ranitidine 150mg Tablets","medicines","H2 blocker for acid indigestion and peptic ulcer disease.",35,55.00,"https://images.pexels.com/photos/3683198/pexels-photo-3683198.jpeg?w=400",null,false,350),
                p("Tramadol 50mg Capsules","medicines","Opioid analgesic for moderate to severe acute pain management.",89,115.0,"https://images.pexels.com/photos/4386486/pexels-photo-4386486.jpeg?w=400",null,false,100),
                p("First Aid Kit Complete 25 Items","medicines","Comprehensive emergency kit with bandages, antiseptics and tools.",499,699.0,"https://images.pexels.com/photos/3985163/pexels-photo-3985163.jpeg?w=400","Best Seller",true,80),

                // ════════════════════════════════════════
                // DEVICES (40 products)
                // ════════════════════════════════════════
                p("Digital Clinical Thermometer","devices","Fast 60-second reading. Fever alert beep. Flexible tip.",299,399.0,"https://images.pexels.com/photos/3825586/pexels-photo-3825586.jpeg?w=400",null,false,60),
                p("Automatic Blood Pressure Monitor","devices","Upper arm cuff. 60-reading memory. FDA approved.",1299,1799.0,"https://images.pexels.com/photos/4386466/pexels-photo-4386466.jpeg?w=400","New",true,30),
                p("Pulse Oximeter Fingertip","devices","SpO2 and pulse rate in 10 seconds. OLED display.",549,749.0,"https://images.pexels.com/photos/3825592/pexels-photo-3825592.jpeg?w=400","Best Seller",true,85),
                p("Glucometer with 25 Test Strips","devices","Blood glucose in 5 seconds. Includes lancets and case.",799,1099.0,"https://images.pexels.com/photos/4386488/pexels-photo-4386488.jpeg?w=400","Sale",true,40),
                p("Nebulizer Machine Compressor","devices","Quiet nebulizer for asthma and respiratory conditions.",1499,1999.0,"https://images.pexels.com/photos/3825594/pexels-photo-3825594.jpeg?w=400",null,false,25),
                p("Heating Pad Electric 30x60cm","devices","Moist or dry heat therapy. 6 heat settings for pain.",649,849.0,"https://images.pexels.com/photos/4386490/pexels-photo-4386490.jpeg?w=400",null,false,45),
                p("Digital Weighing Scale Body","devices","Smart BMI scale with 13 body composition metrics.",1999,2699.0,"https://images.pexels.com/photos/4386492/pexels-photo-4386492.jpeg?w=400","New",true,35),
                p("Wrist Blood Pressure Monitor","devices","Compact wrist-type BP monitor with memory for 60 readings.",899,1199.0,"https://images.pexels.com/photos/4386494/pexels-photo-4386494.jpeg?w=400",null,false,50),
                p("Infrared Forehead Thermometer","devices","Non-contact temperature in 1 second. Hygienic and fast.",799,1099.0,"https://images.pexels.com/photos/3825596/pexels-photo-3825596.jpeg?w=400","Best Seller",true,55),
                p("TENS Unit Pain Relief Device","devices","Transcutaneous electrical nerve stimulation for pain management.",1499,1999.0,"https://images.pexels.com/photos/4386496/pexels-photo-4386496.jpeg?w=400",null,false,25),
                p("Cervical Neck Traction Device","devices","Air-inflatable neck traction for cervical pain and disc issues.",1299,1699.0,"https://images.pexels.com/photos/4386498/pexels-photo-4386498.jpeg?w=400","New",true,20),
                p("Knee Support Brace (Medium)","devices","Neoprene compression knee brace for sports and arthritis.",399,529.0,"https://images.pexels.com/photos/4386500/pexels-photo-4386500.jpeg?w=400","Sale",false,70),
                p("Lumbar Back Support Belt","devices","Adjustable lumbar brace for lower back pain and posture.",549,729.0,"https://images.pexels.com/photos/4386502/pexels-photo-4386502.jpeg?w=400",null,false,55),
                p("Ankle Compression Sleeve Pair","devices","Elastic ankle support for sprains, sports and swelling.",299,399.0,"https://images.pexels.com/photos/4386504/pexels-photo-4386504.jpeg?w=400",null,false,90),
                p("Cervical Pillow Memory Foam","devices","Orthopedic neck pillow for cervical pain and sleep quality.",1199,1599.0,"https://images.pexels.com/photos/4386506/pexels-photo-4386506.jpeg?w=400","Best Seller",true,40),
                p("Cold Hot Gel Pack Reusable","devices","Multipurpose therapy pack for injury, swelling and muscle pain.",199,269.0,"https://images.pexels.com/photos/3825598/pexels-photo-3825598.jpeg?w=400",null,false,100),
                p("Peak Flow Meter Asthma Monitor","devices","Personal best measurement for asthma monitoring and management.",549,729.0,"https://images.pexels.com/photos/3825600/pexels-photo-3825600.jpeg?w=400",null,false,30),
                p("Blood Lancets 100 Pack","devices","Sterile single-use lancets for blood glucose testing.",149,199.0,"https://images.pexels.com/photos/4386508/pexels-photo-4386508.jpeg?w=400",null,false,200),
                p("Glucose Test Strips 50 Count","devices","Compatible strips for popular glucometer brands.",399,529.0,"https://images.pexels.com/photos/4386510/pexels-photo-4386510.jpeg?w=400","Sale",false,120),
                p("Urine Pregnancy Test Kit 2pc","devices","Highly sensitive HCG test. Result in 3 minutes. 99% accurate.",149,199.0,"https://images.pexels.com/photos/3825602/pexels-photo-3825602.jpeg?w=400",null,false,250),
                p("Ovulation Predictor Test Kit 5pc","devices","LH surge detection strips for optimal fertility tracking.",199,269.0,"https://images.pexels.com/photos/3825604/pexels-photo-3825604.jpeg?w=400","New",true,150),
                p("Digital Pedometer Clip-on","devices","Step counter with calories and distance tracking.",499,669.0,"https://images.pexels.com/photos/4386512/pexels-photo-4386512.jpeg?w=400",null,false,60),
                p("Fitness Resistance Bands Set 5pc","devices","Progressive resistance latex bands for home workouts.",699,929.0,"https://images.pexels.com/photos/4386514/pexels-photo-4386514.jpeg?w=400","Best Seller",true,80),
                p("Foam Roller Muscle Massager","devices","High-density EVA foam roller for myofascial release.",799,1049.0,"https://images.pexels.com/photos/4386516/pexels-photo-4386516.jpeg?w=400",null,false,45),
                p("Massage Gun Deep Tissue","devices","Percussive therapy device with 6 heads and 3200rpm.",3499,4699.0,"https://images.pexels.com/photos/4386518/pexels-photo-4386518.jpeg?w=400","New",true,20),
                p("Acupressure Mat and Pillow Set","devices","Shakti-style mat with 6210 pressure points for pain and stress.",999,1299.0,"https://images.pexels.com/photos/4386520/pexels-photo-4386520.jpeg?w=400","Sale",true,35),
                p("Ultrasonic Humidifier 2.5L","devices","Cool mist humidifier for dry air, allergies and better sleep.",1499,1999.0,"https://images.pexels.com/photos/4386522/pexels-photo-4386522.jpeg?w=400",null,false,30),
                p("Air Purifier HEPA H13 Room","devices","True HEPA filter removes 99.97% dust, pollen and bacteria.",4999,6499.0,"https://images.pexels.com/photos/4386524/pexels-photo-4386524.jpeg?w=400","Best Seller",true,15),
                p("Stethoscope Classic III","devices","Dual-sided chest piece for cardiac and respiratory auscultation.",1999,2699.0,"https://images.pexels.com/photos/3825606/pexels-photo-3825606.jpeg?w=400","New",true,20),
                p("Surgical Face Mask N95 Box of 20","devices","Filtering facepiece respirator. 95% filtration efficiency.",499,699.0,"https://images.pexels.com/photos/3985166/pexels-photo-3985166.jpeg?w=400","Sale",false,150),
                p("Disposable Gloves Latex 100pc","devices","Powder-free examination gloves in medium size.",349,469.0,"https://images.pexels.com/photos/3985168/pexels-photo-3985168.jpeg?w=400",null,false,200),
                p("Digital BP Log Health Diary","devices","Printed blood pressure tracking journal with graphs.",149,199.0,"https://images.pexels.com/photos/4386526/pexels-photo-4386526.jpeg?w=400",null,false,100),
                p("Medicine Storage Organizer","devices","Weekly pill organizer with morning noon evening night compartments.",199,269.0,"https://images.pexels.com/photos/4386528/pexels-photo-4386528.jpeg?w=400",null,false,150),
                p("Sharps Disposal Container 1L","devices","Puncture-resistant container for safe needle disposal.",149,199.0,"https://images.pexels.com/photos/4386530/pexels-photo-4386530.jpeg?w=400",null,false,80),
                p("Syringe 5ml Luer Lock 10pc","devices","Sterile disposable syringe with Luer-lock tip.",99,1309.0,"https://images.pexels.com/photos/4386532/pexels-photo-4386532.jpeg?w=400",null,false,200),
                p("IV Cannula 22G 10pc","devices","Sterile intravenous cannula with injection port.",149,199.0,"https://images.pexels.com/photos/4386534/pexels-photo-4386534.jpeg?w=400",null,false,120),
                p("Bandage Crepe 4 Inch","devices","Elastic crepe bandage for sprains, strains and support.",79,109.0,"https://images.pexels.com/photos/3985170/pexels-photo-3985170.jpeg?w=400",null,false,300),
                p("Cotton Wool Ball 100g","devices","Sterile absorbent cotton for wound care and cleansing.",59,79.0,"https://images.pexels.com/photos/3985172/pexels-photo-3985172.jpeg?w=400",null,false,400),
                p("Surgical Tape Micropore 2.5cm","devices","Paper tape for wound dressing, tubes and sensitive skin.",79,99.0,"https://images.pexels.com/photos/3985174/pexels-photo-3985174.jpeg?w=400",null,false,350),
                p("Waterproof Wound Plasters 20pc","devices","Flexible waterproof adhesive bandages for cuts and blisters.",99,129.0,"https://images.pexels.com/photos/3985176/pexels-photo-3985176.jpeg?w=400",null,false,500),

                // ════════════════════════════════════════
                // DENTAL (40 products)
                // ════════════════════════════════════════
                p("Ultra-Soft Toothbrush Pack of 2","dental","BPA-free. Tongue cleaner. For sensitive gums.",89,120.0,"https://images.pexels.com/photos/3786760/pexels-photo-3786760.jpeg?w=400",null,false,400),
                p("Activated Charcoal Whitening Powder","dental","Coconut charcoal for stain removal and fresh breath.",249,349.0,"https://images.pexels.com/photos/3786762/pexels-photo-3786762.jpeg?w=400","Best Seller",true,150),
                p("Clove Oil Toothache Drops 10ml","dental","Pure clove oil for instant toothache and gum pain.",79,99.0,"https://images.pexels.com/photos/3786764/pexels-photo-3786764.jpeg?w=400",null,false,250),
                p("Fluoride Mouthwash 500ml","dental","Alcohol-free fluoride rinse for cavity protection.",189,239.0,"https://images.pexels.com/photos/3786766/pexels-photo-3786766.jpeg?w=400",null,false,180),
                p("Water Flosser Cordless","dental","360 rotating tip. 3 pressure modes. Removes 99.9% plaque.",1199,1599.0,"https://images.pexels.com/photos/3786768/pexels-photo-3786768.jpeg?w=400","New",true,35),
                p("Desensitizing Toothpaste 100g","dental","Potassium nitrate for sensitive teeth. Builds in 2 weeks.",149,199.0,"https://images.pexels.com/photos/3786770/pexels-photo-3786770.jpeg?w=400",null,false,220),
                p("Electric Toothbrush Rechargeable","dental","Sonic technology with 3 modes and 2 minute timer.",1999,2699.0,"https://images.pexels.com/photos/3786772/pexels-photo-3786772.jpeg?w=400","Best Seller",true,55),
                p("Teeth Whitening Strips 14 Treatments","dental","Hydrogen peroxide whitening strips for visibly brighter teeth.",699,929.0,"https://images.pexels.com/photos/3786774/pexels-photo-3786774.jpeg?w=400","New",true,80),
                p("Orthodontic Wax for Braces","dental","Clear dental wax for brace wire and bracket irritation.",99,139.0,"https://images.pexels.com/photos/3786776/pexels-photo-3786776.jpeg?w=400",null,false,200),
                p("Tongue Scraper Stainless Steel","dental","Medical grade tongue cleaner for bacteria and bad breath.",149,199.0,"https://images.pexels.com/photos/3786778/pexels-photo-3786778.jpeg?w=400",null,false,300),
                p("Dental Floss Picks 100pc","dental","F-shaped floss picks for easy interdental cleaning.",149,199.0,"https://images.pexels.com/photos/3786780/pexels-photo-3786780.jpeg?w=400",null,false,280),
                p("Interdental Brushes Pack of 8","dental","Cylindrical brushes for cleaning between teeth and implants.",199,259.0,"https://images.pexels.com/photos/3786782/pexels-photo-3786782.jpeg?w=400",null,false,200),
                p("Neem Wood Toothbrush","dental","Natural neem wood handle with medium soft bristles.",99,139.0,"https://images.pexels.com/photos/3786784/pexels-photo-3786784.jpeg?w=400","Herbal",false,180),
                p("Oil Pulling Coconut Oil 200ml","dental","Organic coconut oil for ayurvedic oral detox and whitening.",249,329.0,"https://images.pexels.com/photos/3786786/pexels-photo-3786786.jpeg?w=400","Herbal",false,120),
                p("Remineralizing Toothpaste Nano HA","dental","Nano-hydroxyapatite paste to repair and strengthen enamel.",349,469.0,"https://images.pexels.com/photos/3786788/pexels-photo-3786788.jpeg?w=400","New",true,90),
                p("Gum Stimulator Rubber Tip","dental","Manual gum massager for circulation and gum health.",99,129.0,"https://images.pexels.com/photos/3786790/pexels-photo-3786790.jpeg?w=400",null,false,150),
                p("Dental Mirror and Probe Set","dental","Stainless steel dental inspection tools for home use.",199,269.0,"https://images.pexels.com/photos/3786792/pexels-photo-3786792.jpeg?w=400",null,false,80),
                p("Calcium Fluoride Dental Gel","dental","Professional-strength fluoride gel for cavity prevention.",299,399.0,"https://images.pexels.com/photos/3786794/pexels-photo-3786794.jpeg?w=400",null,false,65),
                p("Peroxide Teeth Whitening Gel","dental","Carbamide peroxide gel with tray for professional whitening.",499,669.0,"https://images.pexels.com/photos/3786796/pexels-photo-3786796.jpeg?w=400","Sale",true,70),
                p("Antiseptic Clove Toothpaste 100g","dental","Clove and neem herbal paste for cavity and gum protection.",129,169.0,"https://images.pexels.com/photos/3786798/pexels-photo-3786798.jpeg?w=400","Herbal",false,200),
                p("Dental Guard Night Grinding","dental","Boil-and-bite night guard for bruxism and TMJ relief.",499,669.0,"https://images.pexels.com/photos/3786800/pexels-photo-3786800.jpeg?w=400",null,false,50),
                p("Oral B 3D Replacement Brush Heads 3pc","dental","Compatible replacement heads for Oral-B electric brushes.",699,929.0,"https://images.pexels.com/photos/3786802/pexels-photo-3786802.jpeg?w=400","Sale",false,60),
                p("Charcoal Whitening Toothbrush","dental","Activated charcoal-infused bristles for natural whitening.",149,199.0,"https://images.pexels.com/photos/3786804/pexels-photo-3786804.jpeg?w=400",null,false,170),
                p("Dental Cement Temporary Filling","dental","DIY temporary dental cement for lost fillings and crowns.",199,269.0,"https://images.pexels.com/photos/3786806/pexels-photo-3786806.jpeg?w=400",null,false,80),
                p("Gum Conquer Toothpaste 80g","dental","Stannous fluoride paste for gum disease and sensitivity.",199,259.0,"https://images.pexels.com/photos/3786808/pexels-photo-3786808.jpeg?w=400",null,false,130),
                p("Biotene Dry Mouth Gel 40g","dental","Moisturizing oral gel for dry mouth and xerostomia.",299,399.0,"https://images.pexels.com/photos/3786810/pexels-photo-3786810.jpeg?w=400",null,false,70),
                p("Zinc Chloride Mouthwash 250ml","dental","Antibacterial zinc mouthwash for morning breath control.",149,199.0,"https://images.pexels.com/photos/3786812/pexels-photo-3786812.jpeg?w=400",null,false,160),
                p("Enamel Repair Toothpaste 75g","dental","Strontium acetate formula for instant sensitivity relief.",249,329.0,"https://images.pexels.com/photos/3786814/pexels-photo-3786814.jpeg?w=400","New",true,100),
                p("Plaque Disclosing Tablets 30pc","dental","Chewable tablets that reveal plaque for better brushing.",149,199.0,"https://images.pexels.com/photos/3786816/pexels-photo-3786816.jpeg?w=400",null,false,120),
                p("Dental Wax Coated Floss 50m","dental","Silky wax-coated floss for tight contacts and gum line.",99,129.0,"https://images.pexels.com/photos/3786818/pexels-photo-3786818.jpeg?w=400",null,false,250),
                p("Kids Toothbrush Soft Pack of 3","dental","Extra-soft bristles with fun colors for children aged 3-12.",149,199.0,"https://images.pexels.com/photos/3786820/pexels-photo-3786820.jpeg?w=400",null,false,220),
                p("Kids Fluoride Toothpaste Strawberry 75g","dental","Safe low-fluoride paste with fun flavor for children.",99,129.0,"https://images.pexels.com/photos/3786822/pexels-photo-3786822.jpeg?w=400",null,false,280),
                p("Charcoal Mouthwash 300ml","dental","Activated charcoal rinse for deep oral detox and whitening.",199,259.0,"https://images.pexels.com/photos/3786824/pexels-photo-3786824.jpeg?w=400","Sale",false,100),
                p("Bamboo Toothbrush Pack of 4","dental","Eco-friendly biodegradable bamboo handle with soft nylon.",299,399.0,"https://images.pexels.com/photos/3786826/pexels-photo-3786826.jpeg?w=400","Herbal",false,160),
                p("Mouth Ulcer Gel 10g","dental","Benzocaine gel for instant relief from aphthous ulcers.",129,169.0,"https://images.pexels.com/photos/3786828/pexels-photo-3786828.jpeg?w=400",null,false,200),
                p("Dental Floss Tape Woven 30m","dental","Broad woven tape for gentle flossing and gum stimulation.",99,129.0,"https://images.pexels.com/photos/3786830/pexels-photo-3786830.jpeg?w=400",null,false,200),
                p("Professional Tooth Polishing Kit","dental","Pumice-based polishing paste with prophy cup attachment.",349,469.0,"https://images.pexels.com/photos/3786832/pexels-photo-3786832.jpeg?w=400",null,false,40),
                p("Aloe Vera Toothgel 100g","dental","Natural fluoride-free gel with aloe vera for sensitive gums.",129,169.0,"https://images.pexels.com/photos/3786834/pexels-photo-3786834.jpeg?w=400","Herbal",false,180),
                p("Smile Design Whitening Kit","dental","Complete home whitening system with LED light and gel.",1499,1999.0,"https://images.pexels.com/photos/3786836/pexels-photo-3786836.jpeg?w=400","Best Seller",true,45),
                p("Tartar Control Toothpaste 120g","dental","Pyrophosphate formula to prevent calculus and tartar buildup.",179,229.0,"https://images.pexels.com/photos/3786838/pexels-photo-3786838.jpeg?w=400",null,false,190)
        );
    }

    private Product p(String name, String category, String desc,
                      double price, Double oldPrice, String imageUrl,
                      String badge, boolean featured, int stock) {
        return Product.builder()
                .name(name)
                .category(category)
                .description(desc)
                .price(BigDecimal.valueOf(price))
                .oldPrice(oldPrice != null ? BigDecimal.valueOf(oldPrice) : null)
                .imageUrl(imageUrl)
                .badge(badge)
                .featured(featured)
                .active(true)
                .stock(stock)
                .build();
    }
}