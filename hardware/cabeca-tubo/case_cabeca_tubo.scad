// Case da cabeça do tubo — base + tampa (OpenSCAD)
// Peças: fonte SMPS 5 V 10 A (encaixada, sem parafuso), Pro Micro, ESP-01,
// MAX4466, botão TS-F007, XLR macho (saída) e entrada IEC C14 com fusível.
// Medidas das peças: docs/25-CABECA-TUBO-PINAGEM-CASE.md
//
// PART = "base" | "tampa" | "montagem" (prévia com as peças)
//   openscad -D 'PART="base"' -o stl/case_base.stl case_cabeca_tubo.scad
//
// Eixos: X = comprimento (esquerda → direita, vista de frente)
//        Y = profundidade (0 = painel frontal → fundo)
//        Z = altura (0 = chão interno)

use <componentes.scad>

PART = "montagem";
$fn = 48;

// ---------------- Caixa ----------------
in_l = 176;   // interno X
in_w = 100;   // interno Y
in_h = 45;    // interno Z (fonte 35 + 10 de ar em cima)
wall = 3.0;   // paredes (3 mm segura XLR/IEC)
floor_t = 2.4;
lid_t = 3.0;
r_ext = 4;    // raio dos cantos externos

ext_l = in_l + 2*wall;
ext_w = in_w + 2*wall;

// ---------------- Fonte (encaixe) ----------------
smps_L = 110.8; smps_W = 80.0; smps_H = 35.0;   // paquímetro
folga = 0.4;
berco_h = 8; berco_t = 2.4;
pocket_l = smps_L + folga;          // 111.2
pocket_w = smps_W + folga;          // 80.4
pocket_x0 = 0;                      // encostada na parede esquerda
pocket_y0 = in_w - pocket_w;        // encostada no fundo
berco_open = 56;                    // abertura do lado da borneira (fios)

// ---------------- Painel frontal ----------------
xlr_x = 150; xlr_z = 20;            // centro do XLR
xlr_hole = 19.0;                    // corpo Ø 18,0 + folga
xlr_screw_dist = 27;                // ≈ (foto) — MEDIR
m3_clear = 3.2;

btn_x = 70; btn_z = 22.5;           // botão
btn_dome_hole = 4.0;
btn_body = 7.4;                     // corpo 7 + folga
btn_wall_left = 1.2;                // parede que sobra na frente do botão (domo sobressai ~1,4)

mic_x = 30; mic_z = 22.5;           // centro da cápsula
mic_l = 20.0; mic_w = 13.5; mic_cap_h = 6.7;
mic_cap_off = 7.5;                  // centro da cápsula a partir da borda esquerda da placa
mic_hole_x = 1.9; mic_hole_dist = 9.0;

// ---------------- Painel traseiro ----------------
iec_x = 145; iec_z = 22.5;
iec_cut_x = 27.3;                   // 26,7 + 0,6 (eixo das orelhas, horizontal)
iec_cut_z = 31.1;                   // 30,5 + 0,6
iec_screw_dist = 40;                // ≈ (foto) — MEDIR

// ---------------- Pro Micro (USB na parede direita) ----------------
pm_l = 33; pm_w = 18; pm_pcb = 1.6;
pm_y = 41;                          // borda da placa mais perto da frente
pm_z = 6;                           // face de baixo da PCB
pm_usb_over = 1.2;
pm_x0 = in_l - pm_usb_over - pm_l;  // USB fica rente à parede
usb_win_w = 11; usb_win_h = 7.5;

// ---------------- ESP-01 (em pé, guia com ranhura) ----------------
esp_x = 125;                        // plano da placa (YZ)
esp_y0 = 43; esp_l = 24.8; esp_w = 14.3;
esp_z0 = 10;                        // borda de baixo da placa (soquete embaixo)

// ---------------- Tampa ----------------
boss_d = 7;
insert_d = 4.0;                     // insert térmico M3 (ou 2,6 para parafuso auto-atarraxante)
insert_depth = 6;
bosses = [[3, 3], [in_l - 3, 3], [in_l - 3, in_w - 3], [118, in_w - 3]];
lip_h = 3; lip_t = 1.2; lip_gap = 0.4;
rib_x = [30, 80];                   // nervuras que seguram a fonte por cima

// ================= utilidades =================
module rounded_box(l, w, h, r) {
    hull() for (x = [r, l - r]) for (y = [r, w - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}
// coordenadas internas → externas
module at_in() { translate([wall, wall, floor_t]) children(); }

// ================= base =================
module base() {
    difference() {
        union() {
            difference() {
                rounded_box(ext_l, ext_w, floor_t + in_h, r_ext);
                at_in() cube([in_l, in_w, in_h + 1]);
            }
            at_in() {
                berco();
                for (b = bosses) translate([b[0], b[1], -0.5]) cylinder(d = boss_d, h = in_h + 0.5);
                btn_suporte();
                mic_postes();
                pm_berco();
                esp_guia();
            }
        }
        at_in() {
            for (b = bosses) translate([b[0], b[1], in_h - insert_depth]) cylinder(d = insert_d, h = insert_depth + 1);
            furos_frente();
            furos_fundo();
            usb_janela();
            ventilacao_lateral();
        }
        texto_frente();
    }
}

module berco() {
    // paredes do berço: frente da fonte e lado da borneira (esquerda e fundo são as paredes da caixa)
    difference() {
        translate([pocket_x0 - 0.01, pocket_y0 - berco_t, -0.5])
            cube([pocket_l + berco_t, pocket_w + berco_t + 0.01, berco_h + 0.5]);
        translate([pocket_x0 - 1, pocket_y0, -1]) cube([pocket_l + 1, pocket_w + 1, berco_h + 2]);
        // abertura para os fios da borneira
        translate([pocket_x0 + pocket_l - 1, pocket_y0 + (pocket_w - berco_open)/2, -1])
            cube([berco_t + 2, berco_open, berco_h + 2]);
    }
}

module furos_frente() {
    // XLR: corpo + 2 parafusos
    translate([xlr_x, -wall - 1, xlr_z]) rotate([-90, 0, 0]) {
        cylinder(d = xlr_hole, h = wall + 2);
        for (s = [-1, 1]) translate([s*xlr_screw_dist/2, 0, 0]) cylinder(d = m3_clear, h = wall + 2);
    }
    // botão: furo do domo + rebaixo por dentro deixando btn_wall_left
    translate([btn_x, -wall - 1, btn_z]) rotate([-90, 0, 0]) cylinder(d = btn_dome_hole, h = wall + 2);
    translate([btn_x - btn_body/2, -(wall - btn_wall_left), btn_z - btn_body/2])
        cube([btn_body, wall - btn_wall_left + 0.01, btn_body]);
    // microfone: grade de 7 furos Ø1,5 dentro de Ø8
    translate([mic_x, -wall - 1, mic_z]) rotate([-90, 0, 0]) {
        cylinder(d = 1.5, h = wall + 2);
        for (a = [0:60:300]) rotate(a) translate([2.8, 0, 0]) cylinder(d = 1.5, h = wall + 2);
    }
}

module furos_fundo() {
    translate([iec_x, in_w - 1, iec_z]) rotate([-90, 0, 0]) {
        translate([-iec_cut_x/2, -iec_cut_z/2, 0]) cube([iec_cut_x, iec_cut_z, wall + 2]);
        for (s = [-1, 1]) translate([s*iec_screw_dist/2, 0, 0]) cylinder(d = m3_clear, h = wall + 2);
    }
    // ventilação no fundo, em cima da fonte
    for (i = [0:7]) translate([12 + i*11, in_w - 1, 30]) cube([6, wall + 2, 11]);
}

module usb_janela() {
    usb_zc = pm_z + pm_pcb + 1.4;
    translate([in_l - 1, pm_y + pm_w/2 - usb_win_w/2, usb_zc - usb_win_h/2]) cube([wall + 2, usb_win_w, usb_win_h]);
}

module ventilacao_lateral() {
    // entrada de ar na parede esquerda, baixa, ao lado da fonte
    for (i = [0:6]) translate([-wall - 1, pocket_y0 + 6 + i*10, 10]) cube([wall + 2, 5, 18]);
}

module btn_suporte() {
    // moldura que segura o corpo do botão atrás do rebaixo (prender com cola quente)
    d = 4.5; t = 1.2;
    translate([btn_x, 0, btn_z]) difference() {
        translate([-btn_body/2 - t, 0, -btn_body/2 - t]) cube([btn_body + 2*t, d, btn_body + 2*t]);
        translate([-btn_body/2, -1, -btn_body/2]) cube([btn_body, d + 2, btn_body]);
        // fenda para as pernas/fios saírem por baixo
        translate([-btn_body/2 + 1, -1, -btn_body/2 - t - 1]) cube([btn_body - 2, d + 2, t + 2]);
    }
}

module mic_postes() {
    // 2 postes M2 (furo Ø1,6) com a placa encostando neles; cápsula a 0,5 mm da parede
    post_len = mic_cap_h + 0.5;
    board_x0 = mic_x - mic_cap_off;
    for (s = [-1, 1]) translate([board_x0 + mic_hole_x, 0, mic_z + s*mic_hole_dist/2]) rotate([-90, 0, 0])
        difference() {
            cylinder(d = 4.2, h = post_len);
            translate([0, 0, 1]) cylinder(d = 1.6, h = post_len);
        }
}

module pm_berco() {
    // plataforma estreita (12 mm) para as pernas/fios das bordas ficarem livres + batente no fundo
    translate([pm_x0 + 2, pm_y + (pm_w - 12)/2, -0.5]) cube([pm_l - 4, 12, pm_z + 0.5]);
    translate([pm_x0 - 2.4, pm_y + 2, -0.5]) cube([2.4, pm_w - 4, pm_z + 3.5]);
    // trilhos laterais baixos para não escorregar de lado
    for (y = [pm_y - 1.6, pm_y + pm_w + 0.2]) translate([pm_x0 + 8, y, -0.5]) cube([pm_l - 16, 1.4, pm_z + 3]);
}

module esp_guia() {
    // dois pilares com ranhura de 1,4 mm; o ESP-01 entra de cima, em pé, antena para cima
    for (y = [esp_y0 - 1.6, esp_y0 + esp_w - 1.2]) translate([esp_x - 2.5, y, -0.5]) difference() {
        cube([5, 2.8, esp_z0 + 12.5]);
        translate([2.5 - 0.7, (y < esp_y0 ? 1.3 : -1), esp_z0 + 0.5]) cube([1.4, 2.8, 13]);
    }
}

module texto_frente() {
    translate([wall + xlr_x, 0.6, floor_t + xlr_z - 15]) rotate([90, 0, 0])
        linear_extrude(1) text("5V PIXEL - NAO E AUDIO", size = 2.8, halign = "center", font = "Liberation Sans:style=Bold");
    translate([wall + btn_x, 0.6, floor_t + btn_z - 9]) rotate([90, 0, 0])
        linear_extrude(1) text("MODO", size = 3.2, halign = "center", font = "Liberation Sans:style=Bold");
    translate([wall + mic_x, 0.6, floor_t + mic_z - 9]) rotate([90, 0, 0])
        linear_extrude(1) text("MIC", size = 3.2, halign = "center", font = "Liberation Sans:style=Bold");
}

// ================= tampa =================
// Desenhada de cabeça para baixo na posição de uso; para imprimir, PART="tampa" vira a peça.
module tampa() {
    difference() {
        union() {
            rounded_box(ext_l, ext_w, lid_t, r_ext);
            // aba de encaixe por dentro das paredes
            translate([wall + lip_gap, wall + lip_gap, -lip_h]) difference() {
                cube([in_l - 2*lip_gap, in_w - 2*lip_gap, lip_h]);
                translate([lip_t, lip_t, -1]) cube([in_l - 2*lip_gap - 2*lip_t, in_w - 2*lip_gap - 2*lip_t, lip_h + 2]);
            }
            // nervuras que encostam na tampa da fonte
            for (x = rib_x) translate([wall + x - 1, wall + pocket_y0 + 10, -(in_h - smps_H - 0.3)])
                cube([2, pocket_w - 20, in_h - smps_H - 0.3]);
        }
        // folga da aba nos bosses
        for (b = bosses) translate([wall + b[0], wall + b[1], -lip_h - 1]) cylinder(d = boss_d + 1, h = lip_h + 1);
        // parafusos M3 escareados
        for (b = bosses) translate([wall + b[0], wall + b[1], -1]) {
            cylinder(d = m3_clear, h = lid_t + 2);
            translate([0, 0, lid_t + 1 - 1.8]) cylinder(d1 = m3_clear, d2 = 6.4, h = 1.8 + 0.01);
        }
        // ventilação em cima da fonte (sem cortar as nervuras)
        for (i = [0:9]) {
            x = 14 + i*8;
            if (abs(x + 2 - rib_x[0]) > 4 && abs(x + 2 - rib_x[1]) > 4)
                translate([wall + x, wall + pocket_y0 + 8, -1]) cube([4, pocket_w - 16, lid_t + 2]);
        }
    }
}

// ================= montagem (prévia) =================
MOSTRAR_CAIXA = true;
MOSTRAR_TAMPA = false;
module montagem() {
    if (MOSTRAR_CAIXA) color("gainsboro") base();
    if (MOSTRAR_TAMPA) color("gainsboro", 0.4) translate([0, 0, floor_t + in_h]) tampa();
    at_in() {
        translate([pocket_x0 + folga/2, pocket_y0 + folga/2, 0]) smps_5v10a();
        translate([pm_x0, pm_y, pm_z]) pro_micro(pinos = false);
        translate([esp_x + 0.5, esp_y0, esp_z0]) rotate([0, -90, 0]) esp01();
        translate([xlr_x, -wall - 2.3, xlr_z]) rotate([90, 0, 0]) xlr_macho_painel();
        translate([iec_x, in_w + wall + 5.3, iec_z]) rotate([-90, 0, 0]) iec_c14_fusivel();
        translate([btn_x, -(wall - btn_wall_left) - 2.6, btn_z]) rotate([90, 0, 0]) btn_tsf007();
        translate([mic_x - mic_cap_off, mic_cap_h + 0.5 + 1.6, mic_z - mic_w/2]) rotate([90, 0, 0]) max4466();
    }
}

if (PART == "base") base();
else if (PART == "tampa") translate([0, ext_w, lid_t]) rotate([180, 0, 0]) tampa();
else montagem();
