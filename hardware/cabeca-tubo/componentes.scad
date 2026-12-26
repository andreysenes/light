// Cabeça do tubo — modelos simplificados dos componentes (para desenhar o case)
// Medidas em mm. Valores com "MEDIR" vieram de foto com régua (±1 mm):
// confirme com paquímetro antes de imprimir a peça final.
// Use:  use <componentes.scad>   (use, não include: include desenharia a vitrine junto)
// Origem de cada peça: canto inferior esquerdo da placa, face de baixo da PCB em z=0
// (XLR e botão: centro da face frontal, que encosta no painel, em z=0).

$fn = 40;

// ---------------- Pro Micro 5 V (ATmega32U4) ----------------
pm_l = 33.0;  pm_w = 18.0;  pm_pcb = 1.6;   // padrão SparkFun/clones
pm_usb_l = 5.8; pm_usb_w = 7.6; pm_usb_h = 2.8; pm_usb_over = 1.2; // micro-USB, sai 1,2 mm da borda
pm_top = 2.5;                                 // componentes mais altos (cristal / ATmega)
pitch = 2.54;

module pro_micro(pinos = true) {
    color("royalblue") cube([pm_l, pm_w, pm_pcb]);
    color("dimgray") translate([4, 3.5, pm_pcb]) cube([24, 11, pm_top - 0.5]);
    // micro-USB na borda direita (lado do RAW / TX0)
    color("silver") translate([pm_l - pm_usb_l + pm_usb_over, (pm_w - pm_usb_w)/2, pm_pcb])
        cube([pm_usb_l, pm_usb_w, pm_usb_h]);
    // 2 fileiras de 12 furos, pitch 2,54, espaçadas 15,24 mm (0,6")
    if (pinos) for (r = [0, 1]) for (i = [0:11])
        color("gold") translate([1.4 + i*pitch + 0.6, (pm_w - 15.24)/2 + r*15.24, -2.5])
            cylinder(d = 0.9, h = pm_pcb + 3.5);
}

// ---------------- ESP-01 (ESP8266) ----------------
esp_l = 24.8; esp_w = 14.3; esp_pcb = 1.0;
esp_top = 1.3;                     // chip + flash
esp_hdr_h = 2.5; esp_pin = 6.0;    // plástico do header + pino abaixo da placa

module esp01() {
    color("black") cube([esp_l, esp_w, esp_pcb]);
    color("dimgray") translate([6.5, 2.5, esp_pcb]) cube([10, 9, esp_top]);
    // header 2x4 na borda oposta à antena, para baixo
    color("black") translate([0.8, (esp_w - 4*pitch)/2, -esp_hdr_h]) cube([2*pitch, 4*pitch, esp_hdr_h]);
    for (c = [0, 1]) for (r = [0:3])
        color("gold") translate([0.8 + pitch/2 + c*pitch, (esp_w - 4*pitch)/2 + pitch/2 + r*pitch, -esp_hdr_h - esp_pin])
            cylinder(d = 0.64, h = esp_pin + esp_hdr_h + esp_pcb + 0.5);
}

// ---------------- MAX4466 (placa roxa GY-MAX4466) ----------------
mic_l = 20.0; mic_w = 13.5; mic_pcb = 1.6;   // MEDIR
mic_cap_d = 9.7; mic_cap_h = 6.7;            // cápsula de eletreto padrão
mic_hole_d = 2.1; mic_hole_dist = 9.0;       // 2 furos (M2) na borda da cápsula, MEDIR

module max4466() {
    difference() {
        color("purple") cube([mic_l, mic_w, mic_pcb]);
        for (s = [-1, 1]) translate([1.9, mic_w/2 + s*mic_hole_dist/2, -1]) cylinder(d = mic_hole_d, h = 5);
    }
    color("gray") translate([7.5, mic_w/2, mic_pcb]) cylinder(d = mic_cap_d, h = mic_cap_h);
    // pinos VCC/GND/OUT na borda oposta, pitch 2,54
    for (i = [-1:1]) color("gold") translate([mic_l - 1.6, mic_w/2 + i*pitch, -2.5]) cylinder(d = 0.9, h = mic_pcb + 3.5);
}

// ---------------- Botão TS-F007 ----------------
btn_body = 7.0;      // corpo quadrado (MEDIR)
btn_base_h = 2.5;    // base azul
btn_frame_h = 1.5;   // moldura metálica
btn_dome_d = 3.5; btn_dome_h = 2.6;   // domo que aparece no painel
btn_ring_d = 6.0;

// z=0 = topo do domo; corpo cresce para trás (z negativo)
module btn_tsf007() {
    total = btn_base_h + btn_frame_h + btn_dome_h;
    translate([0, 0, -total]) {
        color("royalblue") translate([-btn_body/2, -btn_body/2, 0]) cube([btn_body, btn_body, btn_base_h]);
        color("silver") translate([-btn_body/2, -btn_body/2, btn_base_h]) cube([btn_body, btn_body, btn_frame_h]);
        color("silver") translate([0, 0, btn_base_h + btn_frame_h]) {
            cylinder(d = btn_ring_d, h = 0.8);
            cylinder(d = btn_dome_d, h = btn_dome_h - btn_dome_d/2);
            translate([0, 0, btn_dome_h - btn_dome_d/2]) sphere(d = btn_dome_d);
        }
        // 4 pernas dobradas para trás
        for (x = [-1, 1]) for (y = [-1, 1]) color("gold")
            translate([x*(btn_body/2 + 0.3), y*(btn_body/2 - 1), -4]) cube([0.4, 0.8, 4], center = false);
    }
}

// ---------------- XLR 3 pinos MACHO de painel (flange retangular) ----------------
xlr_fl_l = 34.0; xlr_fl_w = 20.0; xlr_fl_t = 2.3;   // flange (C×L da foto; espessura medida com paquímetro)
xlr_body_d = 18.0; xlr_body_h = 18.0;               // corpo atrás do painel (paquímetro: Ø 18,0; flange+corpo 20,3)
xlr_term_h = 6.0;                                   // terminais de solda + fio
xlr_hole_dist = 27.0; xlr_hole_d = 3.2;             // furos de fixação (MEDIR)

// z=0 = face frontal da flange (encosta na face de dentro ou de fora do painel)
module xlr_macho_painel() {
    color("silver") difference() {
        translate([-xlr_fl_l/2, -xlr_fl_w/2, -xlr_fl_t]) cube([xlr_fl_l, xlr_fl_w, xlr_fl_t]);
        for (s = [-1, 1]) translate([s*xlr_hole_dist/2, 0, -5]) cylinder(d = xlr_hole_d, h = 10);
    }
    color("silver") translate([0, 0, -xlr_fl_t - xlr_body_h]) cylinder(d = xlr_body_d, h = xlr_body_h);
    color("gold") for (a = [90, 210, 330]) rotate(a) translate([5, 0, -xlr_fl_t - xlr_body_h - xlr_term_h])
        cylinder(d = 1.5, h = xlr_term_h);
}

// Recorte no painel para o XLR: furo do corpo + 2 furos de parafuso
module xlr_recorte(esp = 3) {
    translate([0, 0, -esp - 1]) {
        cylinder(d = xlr_body_d + 1.0, h = esp + 2);
        for (s = [-1, 1]) translate([s*xlr_hole_dist/2, 0, 0]) cylinder(d = xlr_hole_d, h = esp + 2);
    }
}

// ---------------- Fonte SMPS 5 V 10 A 50 W ----------------
// Paquímetro (Andrey, dez/2026): comprimento total 110,8 · largura 80,0 · altura 35.
// Tampa ≈ 94 de comprimento (proporção na foto); o resto é borneira + aba da chapa.
smps_total_l = 110.8; smps_w = 80.0; smps_h = 35.0;
smps_base_t = 1.5;                          // chapa da base
smps_l = 94;                                // tampa perfurada (≈)
smps_term_l = 12; smps_term_h = 18;         // borneira de 5 bornes na borda curta
module smps_5v10a() {
    color("silver") cube([smps_total_l, smps_w, smps_base_t]);
    color("lightgray") translate([0, 0, smps_base_t]) cube([smps_l, smps_w, smps_h - smps_base_t]);
    color("black") translate([smps_l, 8, smps_base_t]) cube([smps_term_l, smps_w - 16, smps_term_h]);
}

// Berço de encaixe da fonte na base do case (sem parafuso).
// Gera o anel de paredes; some na base com union(). Abertura no lado da borneira.
module smps_berco(folga = 0.4, parede = 2.4, altura = 8, abertura_borneira = 50) {
    L = smps_total_l + folga; W = smps_w + folga;
    difference() {
        translate([-folga/2 - parede, -folga/2 - parede, 0]) cube([L + 2*parede, W + 2*parede, altura]);
        translate([-folga/2, -folga/2, -1]) cube([L, W, altura + 2]);
        translate([smps_total_l - 1, (smps_w - abertura_borneira)/2, -1]) cube([parede + 5, abertura_borneira, altura + 2]);
    }
}

// ---------------- Entrada AC IEC C14 com porta-fusível (painel, 2 parafusos) ----------------
// Paquímetro: o corpo que entra no painel mede 30,5 × 26,7 (26,7 no eixo das orelhas),
// profundidade total 21,6, flange 5,3 de espessura. Flange (≈ 49 com orelhas × ≈ 33)
// e distância dos furos (≈ 40) ainda são da foto: MEDIR.
iec_fl_l = 49; iec_fl_w = 33; iec_fl_t = 5.3;     // flange: x = eixo das orelhas
iec_body_l = 26.7; iec_body_w = 30.5; iec_body_h = 21.6 - 5.3;  // corpo atrás do painel
iec_hole_dist = 40; iec_hole_d = 3.2;
// z=0 = face frontal da flange
module iec_c14_fusivel() {
    color("dimgray") difference() {
        translate([-iec_fl_l/2, -iec_fl_w/2, -iec_fl_t]) cube([iec_fl_l, iec_fl_w, iec_fl_t]);
        for (s = [-1, 1]) translate([s*iec_hole_dist/2, 0, -5]) cylinder(d = iec_hole_d, h = 10);
    }
    color("dimgray") translate([-iec_body_l/2, -iec_body_w/2, -iec_fl_t - iec_body_h]) cube([iec_body_l, iec_body_w, iec_body_h]);
}
module iec_recorte(esp = 3) {
    translate([0, 0, -esp - 1]) {
        translate([-(iec_body_l + 0.6)/2, -(iec_body_w + 0.6)/2, 0]) cube([iec_body_l + 0.6, iec_body_w + 0.6, esp + 2]);
        for (s = [-1, 1]) translate([s*iec_hole_dist/2, 0, 0]) cylinder(d = iec_hole_d, h = esp + 2);
    }
}

// ---------------- Adaptador ESP-01 5 V (regulador + conversor de nível) ----------------
// Placa pronta com soquete 2x4 em cima e barra de 4 pinos (VCC/GND/TX/RX) numa borda curta.
// Medidas aproximadas (MEDIR a peça real): ~26 × 20 mm; altura total com o ESP-01S deitado ~15 mm.
adp_l = 26; adp_w = 20; adp_pcb = 1.6;
adp_total_h = adp_pcb + 8.5 + 2.5 + 1.0 + 1.3;   // ≈ 14,9: placa + soquete + header do ESP + placa e chips do ESP-01S (MEDIR)
adp_sock_l = 2*2.54 + 0.5; adp_sock_w = 4*2.54 + 0.5; adp_sock_h = 8.5;
module adaptador_esp01(com_esp = true) {
    color("darkblue") cube([adp_l, adp_w, adp_pcb]);
    // soquete 2x4 perto da borda de x = adp_l (oposta à barra de pinos)
    color("black") translate([adp_l - 3 - adp_sock_l, (adp_w - adp_sock_w)/2, adp_pcb]) cube([adp_sock_l, adp_sock_w, adp_sock_h]);
    // regulador
    color("dimgray") translate([4, 3, adp_pcb]) cube([6.5, 7, 1.8]);
    // barra de 4 pinos na borda x = 0, deitada para fora
    for (i = [0:3]) color("gold") translate([-6, (adp_w - 3*2.54)/2 + i*2.54 - 0.32, adp_pcb + 1]) cube([7, 0.64, 0.64]);
    color("black") translate([-2.5, (adp_w - 4*2.54)/2, adp_pcb]) cube([2.5, 4*2.54, 2.5]);
    // ESP-01S (24,8 × 14,3) deitado por cima do adaptador: os pinos dele descem no soquete
    // e a placa fica paralela, com a antena por cima da ponta da barra de pinos
    if (com_esp) translate([adp_l - 3 - adp_sock_l/2 + 0.8 + pitch, (adp_w - esp_w)/2, adp_pcb + adp_sock_h + esp_hdr_h])
        mirror([1, 0, 0]) esp01();
}

// ---------------- Vitrine (prévia de todas as peças) ----------------
module vitrine() {
    translate([0, 0, 0])      pro_micro();
    translate([45, 0, 0])     esp01();
    translate([80, 0, 0])     max4466();
    translate([115, 7, 7])    btn_tsf007();
    translate([150, 10, 0])   rotate([180, 0, 0]) xlr_macho_painel();
    translate([190, 0, 0])    adaptador_esp01();
    translate([0, 35, 0])     smps_5v10a();
    translate([150, 70, 0])   rotate([180, 0, 0]) iec_c14_fusivel();
}

vitrine();
