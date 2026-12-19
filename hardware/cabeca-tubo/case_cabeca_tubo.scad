// Case da cabeça do tubo — base + tampa + pinos de trava (OpenSCAD)
// TUDO SEM PARAFUSO:
//   - fonte encaixada num berço, segura pelas nervuras da tampa
//   - tampa presa por 6 travas que clicam em janelas das paredes
//   - microfone e botão na tampa, presos por travas
//   - XLR e entrada IEC presos com pinos de trava impressos (PART="pinos")
//   - Pro Micro com trava atrás e USB na janela; adaptador ESP-01 5 V num berço com travas
// Medidas das peças: docs/25-CABECA-TUBO-PINAGEM-CASE.md
//
// PART = "base" | "tampa" | "pinos" | "montagem" (prévia com as peças)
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
wall = 3.0;
floor_t = 2.4;
lid_t = 3.0;
r_ext = 4;

ext_l = in_l + 2*wall;
ext_w = in_w + 2*wall;

// ---------------- Fonte (encaixe) ----------------
smps_L = 110.8; smps_W = 80.0; smps_H = 35.0;   // paquímetro
folga = 0.4;
berco_h = 8; berco_t = 2.4;
pocket_l = smps_L + folga;
pocket_w = smps_W + folga;
pocket_x0 = 0;
pocket_y0 = in_w - pocket_w;
berco_open = 56;

// ---------------- Painel frontal: XLR ----------------
xlr_x = 150; xlr_z = 20;
xlr_hole = 19.0;                    // corpo Ø 18,0 + folga
xlr_pin_dist = 27;                  // ≈ (foto) — MEDIR
xlr_flange_t = 2.3;
pin_hole = 3.2;                     // furo dos pinos de trava na parede

// ---------------- Painel traseiro: IEC ----------------
iec_x = 145; iec_z = 22.5;
iec_cut_x = 27.3;                   // 26,7 + 0,6 (eixo das orelhas, horizontal)
iec_cut_z = 31.1;                   // 30,5 + 0,6
iec_pin_dist = 40;                  // ≈ (foto) — MEDIR
iec_ear_t = 5.3;                    // espessura da orelha da IEC — MEDIR (usada no pino)

// ---------------- Tampa: microfone e botão ----------------
mic_x = 128; mic_y = 14;            // centro da cápsula (coordenadas internas)
mic_l = 20.0; mic_w = 13.5; mic_pcb = 1.6;
mic_cap_d = 9.7; mic_cap_h = 6.7;
mic_cap_off = 7.5;                  // centro da cápsula a partir da borda esquerda da placa
btn_x = 160; btn_y = 14;
btn_body = 7.0; btn_fit = 7.4;      // corpo + folga
btn_dome_hole = 4.0;
btn_body_h = 4.0;                   // base azul + moldura metálica
lid_skin = 1.2;                     // tampa fica com 1,2 mm em cima do mic e do botão
snap_t = 1.2;                       // espessura das travas do mic/botão
snap_lip = 0.6;

// ---------------- Pro Micro (USB na parede direita) ----------------
pm_l = 33; pm_w = 18; pm_pcb = 1.6;
pm_y = 41;
pm_z = 6;
pm_usb_over = 1.2;
pm_x0 = in_l - pm_usb_over - pm_l;
usb_win_w = 11; usb_win_h = 7.5;

// ---------------- Adaptador ESP-01 5 V (berço com travas) ----------------
// Placa ~26 × 20 (MEDIR). Fica deitada na frente, entre a fonte e o XLR, com o ESP-01S
// em pé e a antena para cima, a ~20 mm da borneira da fonte.
adp_l = 26; adp_w = 20; adp_pcb = 1.6;  // comprimento (Y) × largura (X)
adp_fit = 0.4;
adp_x0 = 116;                           // borda esquerda da placa (coordenadas internas)
adp_y0 = 4;                             // borda da frente da placa
adp_z = 3;                              // face de baixo da placa (folga para as soldas)

// ---------------- Tampa: aba e travas ----------------
lip_h = 3; lip_t = 1.2; lip_gap = 0.4;
rib_x = [30, 80];
tab_w = 10; tab_t = 1.4; tab_len = 9;      // trava em balanço
tab_bump = 0.8;                            // quanto a trava entra na janela
tab_bump_top = 6.5;                        // topo do dente abaixo da tampa
// [lado, posição ao longo do lado]  lado: 0=frente 1=fundo 2=esquerda 3=direita
tabs = [[0, 55], [0, 105], [2, 30], [2, 70], [3, 25], [3, 80]];

// ================= utilidades =================
module rounded_box(l, w, h, r) {
    hull() for (x = [r, l - r]) for (y = [r, w - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}
module at_in() { translate([wall, wall, floor_t]) children(); }

// Coloca o filho no lado "s" da parede interna, na posição "p" ao longo dela.
// No sistema local: x = ao longo da parede, y = 0 na face interna da parede, crescendo para dentro.
module on_wall(s, p) {
    if (s == 0) translate([p, 0, 0]) children();
    else if (s == 1) translate([p, in_w, 0]) mirror([0, 1, 0]) children();
    else if (s == 2) translate([0, p, 0]) rotate([0, 0, -90]) children();
    else translate([in_l, p, 0]) rotate([0, 0, 90]) children();
}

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
                pm_berco();
                adp_berco();
            }
        }
        at_in() {
            furos_frente();
            furos_fundo();
            usb_janela();
            ventilacao_lateral();
            for (t = tabs) on_wall(t[0], t[1]) janela_trava();
        }
        texto_frente();
    }
}

module berco() {
    difference() {
        translate([pocket_x0 - 0.01, pocket_y0 - berco_t, -0.5])
            cube([pocket_l + berco_t, pocket_w + berco_t + 0.01, berco_h + 0.5]);
        translate([pocket_x0 - 1, pocket_y0, -1]) cube([pocket_l + 1, pocket_w + 1, berco_h + 2]);
        translate([pocket_x0 + pocket_l - 1, pocket_y0 + (pocket_w - berco_open)/2, -1])
            cube([berco_t + 2, berco_open, berco_h + 2]);
    }
}

module furos_frente() {
    translate([xlr_x, -wall - 1, xlr_z]) rotate([-90, 0, 0]) {
        cylinder(d = xlr_hole, h = wall + 2);
        for (s = [-1, 1]) translate([s*xlr_pin_dist/2, 0, 0]) cylinder(d = pin_hole, h = wall + 2);
    }
}

module furos_fundo() {
    translate([iec_x, in_w - 1, iec_z]) rotate([-90, 0, 0]) {
        translate([-iec_cut_x/2, -iec_cut_z/2, 0]) cube([iec_cut_x, iec_cut_z, wall + 2]);
        for (s = [-1, 1]) translate([s*iec_pin_dist/2, 0, 0]) cylinder(d = pin_hole, h = wall + 2);
    }
    for (i = [0:7]) translate([12 + i*11, in_w - 1, 26]) cube([6, wall + 2, 9]);
}

module usb_janela() {
    usb_zc = pm_z + pm_pcb + 1.4;
    translate([in_l - 1, pm_y + pm_w/2 - usb_win_w/2, usb_zc - usb_win_h/2]) cube([wall + 2, usb_win_w, usb_win_h]);
}

module ventilacao_lateral() {
    for (i = [0:6]) translate([-wall - 1, pocket_y0 + 6 + i*10, 8]) cube([wall + 2, 5, 18]);
}

// janela atravessando a parede onde o dente da trava da tampa clica
// (dá para soltar empurrando o dente com uma chave de fenda pequena por fora)
module janela_trava() {
    translate([-(tab_w + 0.6)/2, -wall - 1, in_h - tab_len - 0.4]) cube([tab_w + 0.6, wall + 1.01, tab_len - tab_bump_top + 0.4 + 0.2]);
}

module pm_berco() {
    translate([pm_x0 + 2, pm_y + (pm_w - 12)/2, -0.5]) cube([pm_l - 4, 12, pm_z + 0.5]);
    for (y = [pm_y - 1.6, pm_y + pm_w + 0.2]) translate([pm_x0 + 8, y, -0.5]) cube([pm_l - 16, 1.4, pm_z + 3]);
    // trava atrás: gancho flexível que prende a borda curta da placa (sem pinos no meio dela)
    hook_w = 6;
    translate([pm_x0 - 1.4 - 0.2, pm_y + pm_w/2 - hook_w/2, -0.5]) {
        cube([1.4, hook_w, pm_z + 0.5 + pm_pcb + 0.2 + 1.2]);
        // dente por cima da placa, chanfrado para a placa entrar de cima
        translate([0, 0, pm_z + 0.5 + pm_pcb + 0.2]) hull() {
            cube([1.4, hook_w, 1.2]);
            translate([1.4, 0, 1.2 - 0.01]) cube([1.0, hook_w, 0.01]);
            translate([1.4, 0, 0]) cube([1.0, hook_w, 0.4]);
        }
    }
}

// Berço do adaptador ESP-01 5 V: 4 cantoneiras com degrau (a placa apoia em z = adp_z)
// e 2 travas nos lados compridos. As bordas curtas ficam livres para a barra de pinos.
module adp_berco() {
    L = adp_l + adp_fit; W = adp_w + adp_fit;
    x0 = adp_x0 - adp_fit/2; y0 = adp_y0 - adp_fit/2;
    c = 4; t = 1.2;
    for (cx = [0, 1]) for (cy = [0, 1]) translate([x0 + cx*W, y0 + cy*L, -0.5]) mirror([cx, 0, 0]) mirror([0, cy, 0]) {
        // degrau de apoio
        cube([c, c, adp_z + 0.5]);
        // cantoneira em L que segura a placa no lugar
        translate([-t, -t, 0]) cube([c + t, t, adp_z + 0.5 + adp_pcb + 1.5]);
        translate([-t, -t, 0]) cube([t, c + t, adp_z + 0.5 + adp_pcb + 1.5]);
    }
    // travas no meio dos lados compridos (lados X), dente por cima da placa
    arm_h = adp_z + adp_pcb + 0.2;
    for (s = [0, 1]) translate([s == 0 ? x0 - 1.0 : x0 + W, y0 + L/2 - 4, -0.5]) {
        cube([1.0, 8, arm_h + 0.5 + 1.0]);
        translate([s == 0 ? 1.0 : 0, 0, arm_h + 0.5]) hull() {
            cube([0.01, 8, 1.0]);
            translate([s == 0 ? 0 : -0.6, 0, 0]) cube([0.6, 8, 0.3]);
        }
    }
}

module texto_frente() {
    translate([wall + xlr_x, 0.6, floor_t + xlr_z - 15]) rotate([90, 0, 0])
        linear_extrude(1) text("5V PIXEL - NAO E AUDIO", size = 2.8, halign = "center", font = "Liberation Sans:style=Bold");
}

// ================= tampa =================
// Desenhada na posição de uso: z = 0 é a face de baixo da tampa, as coisas penduradas vão para z negativo.
// coordenadas internas (x, y) → tampa: translate([wall + x, wall + y])
module tampa() {
    difference() {
        union() {
            rounded_box(ext_l, ext_w, lid_t, r_ext);
            // aba de encaixe por dentro das paredes (com folga nas travas)
            translate([wall, wall, 0]) difference() {
                translate([lip_gap, lip_gap, -lip_h]) difference() {
                    cube([in_l - 2*lip_gap, in_w - 2*lip_gap, lip_h]);
                    translate([lip_t, lip_t, -1]) cube([in_l - 2*lip_gap - 2*lip_t, in_w - 2*lip_gap - 2*lip_t, lip_h + 2]);
                }
                for (t = tabs) on_wall(t[0], t[1]) translate([-(tab_w + 2)/2, -1, -lip_h - 1]) cube([tab_w + 2, lip_gap + lip_t + 2, lip_h + 1.01]);
            }
            // nervuras que encostam na tampa da fonte
            for (x = rib_x) translate([wall + x - 1, wall + pocket_y0 + 10, -(in_h - smps_H - 0.3)])
                cube([2, pocket_w - 20, in_h - smps_H - 0.3]);
            // travas da tampa
            translate([wall, wall, 0]) for (t = tabs) on_wall(t[0], t[1]) trava_tampa();
            // suportes do mic e do botão
            translate([wall + mic_x, wall + mic_y, 0]) mic_suporte();
            translate([wall + btn_x, wall + btn_y, 0]) btn_suporte();
        }
        // ventilação em cima da fonte
        for (i = [0:9]) {
            x = 14 + i*8;
            if (abs(x + 2 - rib_x[0]) > 4 && abs(x + 2 - rib_x[1]) > 4)
                translate([wall + x, wall + pocket_y0 + 8, -1]) cube([4, pocket_w - 16, lid_t + 2]);
        }
        // microfone: rebaixo da cápsula + grade de 7 furos
        translate([wall + mic_x, wall + mic_y, 0]) {
            translate([0, 0, -1]) cylinder(d = mic_cap_d + 0.5, h = 1 + lid_t - lid_skin);
            cylinder(d = 1.5, h = lid_t + 1);
            for (a = [0:60:300]) rotate(a) translate([2.8, 0, 0]) cylinder(d = 1.5, h = lid_t + 1);
        }
        // botão: rebaixo do corpo + furo do domo
        translate([wall + btn_x, wall + btn_y, 0]) {
            translate([-btn_fit/2, -btn_fit/2, -1]) cube([btn_fit, btn_fit, 1 + lid_t - lid_skin]);
            cylinder(d = btn_dome_hole, h = lid_t + 1);
        }
        texto_tampa();
    }
}

// trava em balanço com dente para fora (local: x ao longo da parede, y=0 na face interna, z=0 base da tampa)
module trava_tampa() {
    translate([-tab_w/2, lip_gap, -tab_len]) {
        cube([tab_w, tab_t, tab_len + 0.01]);
        // dente: face de cima reta (segura), face de baixo chanfrada (entra clicando)
        hull() {
            translate([0, -tab_bump, tab_len - tab_bump_top - 0.7]) cube([tab_w, tab_bump + 0.01, 0.7]);
            translate([0, 0, 0.3]) cube([tab_w, 0.01, 0.01]);
        }
    }
}

// Suporte do microfone: a cápsula entra no rebaixo e a placa fica presa por 2 travas nos lados compridos.
// A placa fica com o lado da cápsula para cima; os pinos VCC/GND/OUT ficam livres na ponta direita.
module mic_suporte() {
    board_top = -(mic_cap_h - (lid_t - lid_skin));     // face de cima da placa (z), cápsula encosta no fundo do rebaixo
    board_bot = board_top - mic_pcb;
    bx0 = -mic_cap_off - 0.2; bx1 = bx0 + mic_l + 0.4;
    by = (mic_w + 0.4)/2;
    // batentes nos 4 cantos (a placa encosta neles por cima)
    for (x = [bx0, bx1 - 2.5]) for (s = [-1, 1])
        translate([x, s > 0 ? by - 2.5 : -by, board_top]) cube([2.5, 2.5, -board_top + 0.01]);
    // travas nos lados compridos
    for (s = [-1, 1]) translate([-3, s*by, 0]) mirror([0, s < 0 ? 1 : 0, 0])
        snap_arm(8, -board_bot + snap_lip + 0.8);
}

// Suporte do botão: o corpo entra no rebaixo e uma lingueta impressa (PART="pinos")
// desliza por dois túneis por baixo dele, empurrando o botão contra a tampa.
// A lingueta tem 3,2 mm de largura e passa entre as pernas (que ficam nos lados X).
btn_body_bot = (lid_t - lid_skin) - btn_body_h;     // fundo da base azul (z = -2,2)
strip_w = 3.2; strip_t = 1.2; strip_len = 18;
module btn_suporte() {
    tun_h = strip_t + 0.05;
    for (s = [-1, 1]) translate([s > 0 ? 5 : -8, -2.8, btn_body_bot - tun_h - 1.2]) difference() {
        cube([3, 5.6, -(btn_body_bot - tun_h - 1.2) + 0.01]);
        translate([-1, 2.8 - (strip_w + 0.3)/2, 1.2]) cube([5, strip_w + 0.3, tun_h]);
    }
}
module lingueta_botao() {
    cube([strip_len, strip_w, strip_t]);
    translate([strip_len, -1.4, 0]) cube([5, strip_w + 2.8, strip_t + 1.2]);   // puxador
}

// braço de trava pendurado; face interna em y=0 (voltada para y negativo = para dentro), dente na ponta
module snap_arm(w, len) {
    translate([-w/2, 0, -len]) {
        cube([w, snap_t, len + 0.01]);
        hull() {
            translate([0, -snap_lip, 0.8]) cube([w, snap_lip + 0.01, 0.6]);  // face de cima reta: segura a placa
            translate([0, 0, 0]) cube([w, 0.01, 0.01]);                      // chanfro embaixo: entra clicando
        }
    }
}

module texto_tampa() {
    for (t = [[mic_x, mic_y - 10, "MIC"], [btn_x, btn_y - 10, "MODO"]])
        translate([wall + t[0], wall + t[1], lid_t - 0.6]) linear_extrude(1)
            mirror([0, 1, 0]) mirror([0, 1, 0]) text(t[2], size = 3.2, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// ================= pinos de trava (XLR e IEC) =================
// Pino com cabeça redonda por fora e ponta partida com dente que clica atrás da parede.
// Imprime deitado (lado chato na mesa): as duas pernas ficam lado a lado, fortes.
pin_d = 3.0; pin_head_d = 6.5; pin_head_t = 1.6;
module pino(grip) {
    tip = 3.2;
    difference() {
        rotate([0, 90, 0]) union() {
            cylinder(d = pin_head_d, h = pin_head_t);
            cylinder(d = pin_d, h = pin_head_t + grip + 0.01);
            translate([0, 0, pin_head_t + grip]) cylinder(d1 = pin_d + 0.8, d2 = pin_d - 0.6, h = tip);
        }
        translate([pin_head_t + grip - 2, -0.5, -5]) cube([tip + 3, 1.0, 10]);   // fenda: as pernas fecham ao entrar
        translate([-1, -5, -10 - (pin_d/2 - 0.4)]) cube([pin_head_t + grip + tip + 2, 10, 10]);  // lado chato
    }
}
module pinos() {
    // 2 para o XLR (flange 2,3 + parede 3) e 2 para a IEC (orelha + parede 3), com 1 de reserva de cada
    translate([0, 0, pin_d/2 - 0.4]) {   // lado chato na mesa (z = 0)
        for (i = [0:2]) translate([0, i*9, 0]) pino(xlr_flange_t + wall + 0.2);
        for (i = [0:2]) translate([18, i*9, 0]) pino(iec_ear_t + wall + 0.2);
    }
    translate([0, 30, 0]) lingueta_botao();
    translate([0, 38, 0]) lingueta_botao();   // reserva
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
        // adaptador: barra de pinos virada para o fundo (+Y), soquete/ESP perto da frente
        translate([adp_x0, adp_y0 + adp_l, adp_z]) rotate([0, 0, -90]) adaptador_esp01();
        translate([xlr_x, -wall - xlr_flange_t, xlr_z]) rotate([90, 0, 0]) xlr_macho_painel();
        translate([iec_x, in_w + wall + 5.3, iec_z]) rotate([-90, 0, 0]) iec_c14_fusivel();
        // mic e botão pendurados na tampa
        translate([0, 0, in_h]) {
            translate([mic_x - mic_cap_off, mic_y - mic_w/2, -(mic_cap_h - (lid_t - lid_skin)) - mic_pcb]) max4466();
            translate([btn_x, btn_y, lid_t - lid_skin + 2.6]) btn_tsf007();
        }
    }
}

if (PART == "base") base();
else if (PART == "tampa") translate([0, ext_w, lid_t]) rotate([180, 0, 0]) tampa();
else if (PART == "pinos") pinos();
else montagem();
