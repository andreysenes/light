// Case da cabeça do tubo — DOIS ANDARES — base + prateleira + tampa + pinos de trava (OpenSCAD)
// Andar de baixo: só a fonte. Andar de cima (sobre a prateleira): Pro Micro, adaptador ESP-01,
// XLR e entrada IEC. Microfone e botão na tampa.
// TUDO SEM PARAFUSO:
//   - fonte encaixada entre as paredes e os batentes do chão, presa por cima por 4 linguetas recortadas nas paredes
//   - prateleira apoiada em degraus das paredes, 5 mm acima da fonte (ar para a tampa perfurada)
//   - prateleira presa por 4 travas que clicam em janelas das paredes da frente e do fundo
//   - tampa presa por 5 travas que clicam em janelas das paredes
//   - microfone e botão na tampa, presos por travas
//   - XLR e entrada IEC lado a lado na parede direita, presos com pinos de trava impressos (PART="pinos")
//   - Pro Micro com trava e USB na janela da esquerda; adaptador ESP-01 5 V num berço com travas
// A ponta direita da prateleira fica aberta (vão de 29 mm) por cima da borneira da fonte:
// os fios da IEC descem e os do 5 V sobem por ali.
// Medidas das peças: docs/25-CABECA-TUBO-PINAGEM-CASE.md
//
// PART = "base" | "prateleira" | "tampa" | "pinos" | "montagem" (prévia com as peças)
//
// Eixos: X = comprimento (esquerda → direita, vista de frente; borneira da fonte à direita)
//        Y = profundidade (0 = painel frontal → fundo)
//        Z = altura (0 = chão interno)

use <componentes.scad>

PART = "montagem";
$fn = 48;

// ---------------- Fonte (andar de baixo) ----------------
smps_L = 110.8; smps_W = 80.0; smps_H = 35.0;   // paquímetro
folga = 0.4;
wire_gap = 14;                      // vão entre a ponta da borneira e a parede direita, para os fios virarem para cima

// ---------------- Caixa ----------------
in_l = smps_L + folga + wire_gap;   // interno X  (125,2)
in_w = smps_W + 2;                  // interno Y  (82)
shelf_t = 2.4;                      // espessura da prateleira
air_gap = 5;                        // ar em cima da tampa perfurada da fonte
shelf_bot = smps_H + air_gap;       // face de baixo da prateleira: apoia em degraus das paredes (40)
shelf_top = shelf_bot + shelf_t;    // face de cima da prateleira (42,4)
up_h = 38;                          // altura livre do andar de cima
in_h = shelf_top + up_h;            // interno Z (80,4)
wall = 3.0;
floor_t = 2.4;
lid_t = 3.0;
r_ext = 4;

ext_l = in_l + 2*wall;
ext_w = in_w + 2*wall;

// guias da fonte: nervuras nas paredes da frente/fundo e batentes no chão do lado da borneira
guide_t = 0.6;
guide_x = [2, 50.4];
stop_x0 = smps_L + folga;           // batentes começam logo depois da fonte
// linguetas das paredes que seguram a fonte por cima (recortadas na própria parede da frente e do fundo)
hold_x = [24, 78];                  // ao longo da tampa da fonte (0..94)
hold_w = 8; hold_t = 1.5;           // largura e espessura da lingueta
hold_z0 = 12;                       // raiz da lingueta
hold_top = smps_H + 2;              // ponta livre (37)
hold_bump = 1.6;                    // quanto o dente avança por cima da borda da fonte
ledge = 2;                          // degrau que apoia a prateleira (45°, imprime sem suporte)

// ---------------- Prateleira ----------------
shelf_l = 96;                       // cobre a fonte até antes da borneira; o resto é o vão dos fios
shelf_gap = 0.4;                    // folga da prateleira para as paredes
stab_w = 10; stab_t = 1.4; stab_h = 9;      // travas da prateleira (sobem da borda)
stab_bump = 0.6;                            // quanto o dente entra na janela
stab_tooth_top = 8;                         // topo do dente acima da face de cima da prateleira
stab_tooth_len = 2;                         // chanfro do dente
stabs = [[0, 20], [0, 80], [1, 20], [1, 80]];  // [lado, x]

// ---------------- Parede direita (andar de cima): XLR, ao lado da IEC ----------------
// Orelhas na vertical (flange 20 de largura) para caber ao lado da IEC.
xlr_y = 65; xlr_z = shelf_top + 18;
xlr_hole = 19.0;                    // corpo Ø 18,0 + folga
xlr_pin_dist = 27;                  // ≈ (foto) — MEDIR
xlr_flange_t = 2.3;
pin_hole = 3.2;                     // furo dos pinos de trava na parede

// ---------------- Parede direita (andar de cima): IEC ----------------
// Fica em cima do vão dos fios, perto da borneira: o fio da rede desce direto.
// IEC na metade da frente, XLR na metade do fundo (rede e 5 V ficam separados ~25 mm).
iec_y = 27.5; iec_z = shelf_top + 19;
iec_cut_y = 27.3;                   // 26,7 + 0,6 (eixo das orelhas, horizontal)
iec_cut_z = 31.1;                   // 30,5 + 0,6
iec_pin_dist = 40;                  // ≈ (foto) — MEDIR
iec_ear_t = 5.3;                    // espessura da orelha da IEC — MEDIR (usada no pino)

// ---------------- Tampa: microfone e botão ----------------
mic_x = 25; mic_y = 14;             // centro da cápsula (coordenadas internas)
mic_l = 20.0; mic_w = 13.5; mic_pcb = 1.6;
mic_cap_d = 9.7; mic_cap_h = 6.7;
mic_cap_off = 7.5;                  // centro da cápsula a partir da borda esquerda da placa
btn_x = 52; btn_y = 14;
btn_body = 7.0; btn_fit = 7.4;      // corpo + folga
btn_dome_hole = 4.0;
btn_body_h = 4.8;                   // base azul + moldura + anel do domo (o anel fica embaixo da pele da tampa)
lid_skin = 1.2;                     // tampa fica com 1,2 mm em cima do mic e do botão
snap_t = 1.2;                       // espessura das travas do mic/botão
snap_lip = 0.6;

// ---------------- Pro Micro (na prateleira, USB na parede esquerda) ----------------
pm_l = 33; pm_w = 18; pm_pcb = 1.6;
pm_y = 51;                          // borda da frente da placa
pm_z = 6;                           // face de baixo da placa acima da prateleira
pm_usb_over = 1.2;
usb_win_w = 11; usb_win_h = 7.5;

// ---------------- ESP-01S, S09 e capacitor (berços com travas na prateleira) ----------------
// Placa genérica: 2 apoios embaixo, paredes curtas nos lados compridos e 2 travas que clicam por cima.
brd_fit = 0.4;
// ESP-01S 24,8 × 14,3 virado (chip para baixo, barra 2×4 para cima, fios dupont por cima).
esp_l = 24.8; esp_w = 14.3; esp_pcb = 1.0;
esp_x0 = 40; esp_y0 = 50;               // canto da placa (x = largura 14,3, y = comprimento 24,8)
esp_z = 1.8;                            // face de baixo da placa (o chip de 1,3 fica embaixo, livre)
// S09 ~22 × 17 (MEDIR): furos nas bordas curtas, então apoios e travas só nos lados compridos.
s09_l = 22; s09_w = 17; s09_pcb = 1.2;
s09_x0 = 68; s09_y0 = 52;
s09_z = 1.0;                            // face de baixo da placa
// Capacitor 220 µF 16 V (Ø 6,3 × 11, MEDIR) em pé, numa presilha em C, ao lado do S09.
cap_d = 6.3;
cap_x = 61.5; cap_y = 62;

// ---------------- Tampa: aba e travas ----------------
lip_h = 3; lip_t = 1.2; lip_gap = 0.4;
tab_w = 10; tab_t = 1.4; tab_len = 9;      // trava em balanço
tab_bump = 0.8;                            // quanto a trava entra na janela
tab_bump_top = 6.5;                        // topo do dente abaixo da tampa
// [lado, posição ao longo do lado]  lado: 0=frente 1=fundo 2=esquerda 3=direita
// (a parede direita fica sem trava: a IEC ocupa o meio dela)
tabs = [[0, 22], [0, 108], [1, 22], [1, 108], [2, 41]];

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
            at_in() { guias_fonte(); degraus_prateleira(); for (x = hold_x) for (s = [0, 1]) on_wall(s, x) dente_fonte(); }
        }
        at_in() {
            furos_xlr();
            furos_direita();
            usb_janela();
            ventilacao();
            for (t = tabs) on_wall(t[0], t[1]) janela_trava();
            for (t = stabs) on_wall(t[0], t[1]) janela_prateleira();
            for (x = hold_x) for (s = [0, 1]) on_wall(s, x) recorte_lingueta();
        }
    }
}

// nervuras nas paredes (centram a fonte em Y) e batentes no chão (seguram em X),
// fora da faixa da borneira para não atrapalhar os fios
module guias_fonte() {
    for (x = guide_x) for (s = [0, 1]) on_wall(s, x) translate([0, -0.5, -0.5]) cube([1.2, guide_t + 0.5, smps_H - 5 + 0.5]);
    for (y = [-0.5, in_w - 6]) translate([stop_x0, y, -0.5]) cube([3, 6.5, 6.5]);
}

// degraus em 45° nas paredes da frente, do fundo e da esquerda, onde a prateleira apoia
module degraus_prateleira() {
    for (s = [0, 1]) on_wall(s, 0) translate([0, 0, shelf_bot]) rotate([0, 90, 0]) linear_extrude(shelf_l)
        polygon([[0, -0.5], [0, ledge], [ledge, -0.5]]);
    on_wall(2, in_w) translate([0, 0, shelf_bot]) rotate([0, 90, 0]) linear_extrude(in_w)
        polygon([[0, -0.5], [0, ledge], [ledge, -0.5]]);
}

// Lingueta recortada na parede (raiz embaixo, ponta livre em cima). O dente chanfrado
// abre quando a fonte desce e fecha por cima da borda da tampa dela.
// Para tirar a fonte: puxe a ponta da lingueta para fora pela fenda de cima.
module recorte_lingueta() {
    // fendas dos lados e de cima, atravessando a parede
    for (sx = [-1, 1]) translate([sx*(hold_w/2 + 0.5) - 0.5, -wall - 1, hold_z0]) cube([1, wall + 1.01, hold_top - hold_z0 + 1]);
    translate([-hold_w/2 - 1, -wall - 1, hold_top]) cube([hold_w + 2, wall + 1.01, 1]);
    // afina a lingueta por fora (fica com hold_t)
    translate([-hold_w/2 - 0.01, -wall - 1, hold_z0]) cube([hold_w + 0.02, wall + 1 - hold_t, hold_top - hold_z0 + 0.01]);
}
module dente_fonte() {
    // face de baixo reta em smps_H + 0,2 (segura a fonte), chanfro em cima (a fonte entra empurrando)
    translate([-hold_w/2, 0, 0]) hull() {
        translate([0, -0.01, smps_H + 0.2]) cube([hold_w, hold_bump + 0.01, 0.4]);
        translate([0, -0.01, hold_top - 0.01]) cube([hold_w, 0.02, 0.01]);
    }
}

module furos_xlr() {
    translate([in_l - 1, xlr_y, xlr_z]) rotate([0, 90, 0]) {
        // furo em "gota" (topo em 45° com ponte curta de ~5 mm): imprime sem suporte;
        // a ponta fica escondida atrás da flange do XLR
        intersection() {
            hull() {
                cylinder(d = xlr_hole, h = wall + 2);
                rotate([0, 0, 180]) translate([xlr_hole/2*sqrt(2) - 0.01, 0, 0]) rotate([0, 0, 45]) cube([0.01, 0.01, wall + 2]);
            }
            translate([-11, -xlr_hole, -1]) cube([11 + xlr_hole, 2*xlr_hole, wall + 4]);
        }
        for (s = [-1, 1]) translate([s*xlr_pin_dist/2, 0, 0]) cylinder(d = pin_hole, h = wall + 2);
    }
}

module furos_direita() {
    translate([in_l - 1, iec_y, iec_z]) {
        translate([0, -iec_cut_y/2, -iec_cut_z/2]) cube([wall + 2, iec_cut_y, iec_cut_z]);
        for (s = [-1, 1]) translate([0, s*iec_pin_dist/2, 0]) rotate([0, 90, 0]) cylinder(d = pin_hole, h = wall + 2);
    }
}

module usb_janela() {
    usb_zc = shelf_top + pm_z + pm_pcb + 1.4;
    translate([-wall - 1, pm_y + pm_w/2 - usb_win_w/2, usb_zc - usb_win_h/2]) cube([wall + 2, usb_win_w, usb_win_h]);
}

// Andar de baixo: fendas estreitas (3 mm) na frente, no fundo e na esquerda, em volta da fonte.
// Andar de cima: fendas no fundo, perto do teto — o ar quente sobe pelo vão dos fios e sai por elas.
module ventilacao() {
    for (i = [0:11]) let(x = 6 + i*8) if (min([for (h = hold_x) abs(x + 1.5 - h)]) > 7)
        for (y = [-wall - 1, in_w - 1]) translate([x, y, 8]) cube([3, wall + 2, 20]);
    for (i = [0:6]) translate([-wall - 1, 14 + i*9, 8]) cube([wall + 2, 3, 20]);
    for (i = [0:9]) translate([28 + i*8, in_w - 1, shelf_top + 14]) cube([3, wall + 2, 14]);
}

// janela atravessando a parede onde o dente da trava da tampa clica
// (dá para soltar empurrando o dente com uma chave de fenda pequena por fora)
module janela_trava() {
    translate([-(tab_w + 0.6)/2, -wall - 1, in_h - tab_len - 0.4]) cube([tab_w + 0.6, wall + 1.01, tab_len - tab_bump_top + 0.4 + 0.2]);
}

// janela das travas da prateleira (o dente clica de cima para baixo; solta empurrando por fora)
module janela_prateleira() {
    translate([-(stab_w + 0.6)/2, -wall - 1, shelf_top + stab_tooth_top - stab_tooth_len - 0.4])
        cube([stab_w + 0.6, wall + 1.01, stab_tooth_len + 0.4 + 0.2]);
}

// ================= prateleira =================
// Desenhada com z = 0 na face de cima (as peças ficam em z > 0). Imprime deitada, face de baixo na mesa.
// Apoia nos degraus das paredes, 5 mm acima da fonte (ar para a tampa perfurada); as travas a seguram.
// Coordenadas internas em x/y.
module prateleira() {
    difference() {
        union() {
            translate([shelf_gap, shelf_gap, -shelf_t]) cube([shelf_l - shelf_gap, in_w - 2*shelf_gap, shelf_t]);
            // travas que sobem da borda e clicam nas janelas das paredes
            for (t = stabs) on_wall(t[0], t[1]) trava_prateleira();
            // Pro Micro: berço desenhado com o USB para +x e girado 180° (USB na parede esquerda)
            translate([pm_usb_over + pm_l, pm_y + pm_w, 0]) rotate([0, 0, 180]) pm_berco();
            bercos_eletronica();
        }
    }
}

// trava da prateleira — braço de 9 mm, dente de 0,6 mm (≈ 2 % de deformação no PETG)
// (local: x ao longo da parede, y=0 na face interna, z=0 face de cima da prateleira)
module trava_prateleira() {
    translate([-stab_w/2, shelf_gap, -shelf_t]) {
        cube([stab_w, stab_t, shelf_t + stab_h]);
        // dente: chanfro embaixo (entra clicando ao descer), face de cima reta (segura a prateleira)
        translate([0, 0, shelf_t]) hull() {
            translate([0, -stab_bump, stab_tooth_top - 0.4]) cube([stab_w, stab_bump + 0.01, 0.4]);
            translate([0, 0, stab_tooth_top - stab_tooth_len - 0.4]) cube([stab_w, 0.01, 0.01]);
        }
    }
}

// Berço do Pro Micro em coordenadas da placa (canto da placa na origem, USB para +x, z=0 na prateleira)
module pm_berco() {
    translate([2, (pm_w - 12)/2, -0.5]) cube([pm_l - 4, 12, pm_z + 0.5]);
    for (y = [-1.6, pm_w + 0.2]) translate([8, y, -0.5]) cube([pm_l - 16, 1.4, pm_z + 3]);
    // trava atrás: gancho flexível que prende a borda curta da placa (sem pinos no meio dela)
    hook_w = 6;
    translate([-1.4 - 0.2, pm_w/2 - hook_w/2, -0.5]) {
        cube([1.4, hook_w, pm_z + 0.5 + pm_pcb + 0.2 + 1.2]);
        translate([0, 0, pm_z + 0.5 + pm_pcb + 0.2]) hull() {
            cube([1.4, hook_w, 1.2]);
            translate([1.4, 0, 1.2 - 0.01]) cube([1.0, hook_w, 0.01]);
            translate([1.4, 0, 0]) cube([1.0, hook_w, 0.4]);
        }
    }
}

// Berço de placa em coordenadas da prateleira (z = 0 na face de cima).
// L ao longo de x, W ao longo de y; apoios e travas ficam nos lados compridos (y = 0 e y = W).
module berco_placa(x0, y0, L, W, pcb, z, sup = [[2, 6], [-8, 6]], arm_x = 0.5) {
    Lf = L + brd_fit; Wf = W + brd_fit;
    t = 1.2; arm_w = 4; arm_h = z + pcb + 0.2;
    translate([x0 - brd_fit/2, y0 - brd_fit/2, 0]) {
        for (sy = [0, 1]) for (sp = sup) {
            sx = sp[0] < 0 ? Lf + sp[0] : sp[0];
            // apoio embaixo da borda e parede baixa por fora
            translate([sx, sy == 0 ? 0 : Wf - 2, -0.5]) cube([sp[1], 2, z + 0.5]);
            translate([sx, sy == 0 ? -t : Wf, -0.5]) cube([sp[1], t, z + 0.5 + pcb + 0.8]);
        }
        // travas no meio dos lados compridos
        for (sy = [0, 1]) translate([Lf*arm_x - arm_w/2, sy == 0 ? -t : Wf, -0.5]) {
            cube([arm_w, t, arm_h + 0.5 + 1.0]);
            translate([0, sy == 0 ? t : 0, arm_h + 0.5]) hull() {
                cube([arm_w, 0.01, 1.0]);
                translate([0, sy == 0 ? 0 : -0.6, 0]) cube([arm_w, 0.6, 0.3]);
            }
        }
    }
}

// Presilha em C do capacitor (abre para a frente, -y): segura por atrito e pelos 2 lábios.
module cap_presilha() {
    r = cap_d/2 + 0.2; t = 1.2; h = 6;
    translate([cap_x, cap_y, -0.5]) difference() {
        cylinder(r = r + t, h = h + 0.5, $fn = 40);
        translate([0, 0, 0.5 + 0.8]) cylinder(r = r, h = h + 1, $fn = 40);
        translate([0, 0, -1]) cylinder(r = r - 1, h = h + 3, $fn = 40);   // furo das pernas
        translate([-(cap_d*0.75)/2, -r - t - 1, 0.5 + 0.8]) cube([cap_d*0.75, r + t, h + 1]);
    }
}

module bercos_eletronica() {
    // ESP-01S: comprimento ao longo de y → berço girado; apoios longe do chip (centro da placa)
    translate([esp_x0 + esp_w, esp_y0, 0]) rotate([0, 0, 90]) berco_placa(0, 0, esp_l, esp_w, esp_pcb, esp_z, sup = [[1, 5], [-6, 5]], arm_x = 0.5);
    berco_placa(s09_x0, s09_y0, s09_l, s09_w, s09_pcb, s09_z, sup = [[3, 5], [-8, 5]], arm_x = 0.5);
    cap_presilha();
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
            // travas da tampa
            translate([wall, wall, 0]) for (t = tabs) on_wall(t[0], t[1]) trava_tampa();
            // suportes do mic e do botão
            translate([wall + mic_x, wall + mic_y, 0]) mic_suporte();
            translate([wall + btn_x, wall + btn_y, 0]) btn_suporte();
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
btn_body_bot = (lid_t - lid_skin) - btn_body_h;     // fundo da base azul (z = -3,0)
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

// pinos e lingueta na posição montada (coordenadas do mundo, só para a prévia)
module pinos_montados() {
    for (sz = [-1, 1]) translate([ext_l + xlr_flange_t + pin_head_t, wall + xlr_y, floor_t + xlr_z + sz*xlr_pin_dist/2]) mirror([1, 0, 0]) pino(xlr_flange_t + wall + 0.2);
    for (sy = [-1, 1]) translate([ext_l + iec_ear_t + pin_head_t, wall + iec_y + sy*iec_pin_dist/2, floor_t + iec_z]) mirror([1, 0, 0]) pino(iec_ear_t + wall + 0.2);
    translate([wall + btn_x - 9, wall + btn_y - strip_w/2, floor_t + in_h + btn_body_bot - (strip_t + 0.05)]) lingueta_botao();
}

// ================= montagem (prévia) =================
MOSTRAR_CAIXA = true;
MOSTRAR_PRATELEIRA = true;
MOSTRAR_TAMPA = false;
module montagem() {
    if (MOSTRAR_CAIXA) color("gainsboro") base();
    at_in() {
        if (MOSTRAR_PRATELEIRA) color("lightsteelblue") translate([0, 0, shelf_top]) prateleira();
        translate([folga/2, (in_w - smps_W)/2, 0]) smps_5v10a();
        translate([0, 0, shelf_top]) {
            translate([pm_usb_over + pm_l, pm_y + pm_w, pm_z]) rotate([0, 0, 180]) pro_micro(pinos = false);
            // ESP-01S solto, preso só pelos fios: virado com a barra 2×4 para cima
            translate([esp_x0 + esp_w, esp_y0, esp_z + esp_pcb]) rotate([0, 0, 90]) mirror([0, 0, 1]) esp01();
            translate([s09_x0, s09_y0, s09_z]) s09();
            translate([cap_x, cap_y, 0.8]) cap_220u();
        }
        translate([in_l + wall + xlr_flange_t, xlr_y, xlr_z]) rotate([0, 90, 0]) xlr_macho_painel();
        translate([in_l + wall + 5.3, iec_y, iec_z]) rotate([0, 90, 0]) rotate([0, 0, 90]) iec_c14_fusivel();
        // mic e botão pendurados na tampa
        translate([0, 0, in_h]) {
            translate([mic_x - mic_cap_off, mic_y - mic_w/2, -(mic_cap_h - (lid_t - lid_skin)) - mic_pcb]) max4466();
            translate([btn_x, btn_y, btn_body_bot + 6.6]) btn_tsf007();   // 6,6 = base até o topo do domo
        }
    }
    color("orange") pinos_montados();
    if (MOSTRAR_TAMPA) color("gainsboro", 0.4) translate([0, 0, floor_t + in_h]) tampa();
}

if (PART == "base") base();
else if (PART == "prateleira") translate([0, 0, shelf_t]) prateleira();
else if (PART == "tampa") translate([0, ext_w, lid_t]) rotate([180, 0, 0]) tampa();
else if (PART == "pinos") pinos();
else montagem();
