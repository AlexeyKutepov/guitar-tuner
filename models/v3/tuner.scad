// Guitar tuner | electronics rev 05 | enclosure 03 | millimetres
// F5: installed components, F6: printable geometry. Export a single part via -D.
part = "exploded"; // [exploded,assembly,front,back,button,socket,strap,rail,plate,coupon,hardware,foot,desk,guard,guarded,bridge,ports]
// XY seen from inside the face, looking at the PCB backs. +Y is the bottom edge.
fit = 0.30;          // clearance per side of PCB pockets
button_gap = 0.30;   // radial
pilot = 1.70;        // pilot for 2 mm thread-forming screws, verify on coupon
screen_dx = -0.85;   // active area relative to PCB centre
// Port profile is the OUTSIDE of the connector can, not the plug opening.
// U1 Waveshare STEP, USB shell front section. U3 is an adjustable estimate.
pc_w=8.94; pc_h=3.16; pc_r=1.28;
// Micro-B exterior, rounded bounding profile until a front measurement.
chg_w=7.8; chg_h=2.9; chg_r=.40;
pc_gap=0.25; chg_gap=0.25;
usb_pc_z=8.92;
// U3 Gaqqee TP5400: fit from measurements before printing. Defaults are
// ZJYUNJIE v1.0, estimated from photos assuming a 2.54 mm header pitch.
// Micro-B to the top, component side toward the front of the tuner.
board_w=20;
board_l=45;
usb_dx=-5.15; // USB axis offset from centre of PCB
usb_chg_z=8.65;
chg_overhang=0.65;
chg_pcb=1.60;
chg_tape=.50;
edge_setback=2.25; // board edge from outside wall
led_d=1.2; // zero omits both holes
led_x=[-8.85,-7.2];
led_y=23.45; // from PCB edge with USB
key_w = 3.4;
key_d = 2.4;
press = 0;           // [0:0.1:2.6]
$fn = $preview ? 32 : 56;
e=0.02;
W=80; H=60; R=6.6; D=23; wall=1.9; floor_z=2; split=12.8;
X=20.36; Y=-10.85; sx=-29.65; sy=15.20; mx=-30.15; my=-10.5;
u3=-11.6; cy=-H/2+edge_setback+board_l/2;
u3_z=usb_chg_z+chg_h/2;
port_inset=edge_setback-chg_overhang;
assert(port_inset>=0 && edge_setback>=2.05 && edge_setback<=3.5);
assert(board_w>=18 && board_w<=20 && board_l>=39 && cy+board_l/2<=25);
assert(abs(usb_dx)<=6 && chg_pcb>=.8 && chg_pcb<=1.8);
module leds(){if(led_d>0)for(x=led_x)at(u3+x,-H/2+edge_setback+led_y)children();}
// Protected 1S 1000 mAh, overall envelope INCLUDING pouch tabs and PCM.
cell_w=52; cell_h=34; cell_t=5.5;
cell_x=3; cell_y=-10.6; cell_z=D-floor_z-0.5-cell_t;
assert(cell_z>=lip_z+rail_t+1.55+1,"Leave 1 mm over screw heads");
assert(cell_y-cell_h/2>=-H/2+wall+.4 && cell_y+cell_h/2<=6.5);
assert(abs(cell_x)+cell_w/2<=31);
face=[0.89,0.875,0.81]; base=[0.11,0.15,0.18]; hot=[1,0.31,0.045];
lip_z=10.60; rail_t=1.8; seat=6.2; key_z=7.5; shoulder=15.6;
assert(cell_z>lip_z+rail_t+1 && usb_pc_z+pc_h/2+pc_gap<split);
assert(fit>0 && fit<0.6 && press>=0 && press<=2.6);
module at(x,y,z=0) { translate([x,y,z]) children(); }
module block(w,h,z,t) {at(-w/2,-h/2,z) cube([w,h,t]);}
module disk(d,z,t){at(0,0,z)cylinder(d=d,h=t);}
module rr(w,h,r){ hull() for(i=[-1,1],j=[-1,1]) translate([i*(w/2-r),j*(h/2-r)])circle(r=r); }
module slab(w,h,r,z,t){at(0,0,z) linear_extrude(t)rr(w,h,r);}
module taper(w,h,r,z,a,b,t){
  hull() for(i=[0,1]) let(k=i==0?a:b)slab(w-2*k,h-2*k,r-k,z+i*(t-0.01),0.01);
}
module tube(d,z,t,bore,depth){
  difference(){disk(d,z,t);disk(bore,z+t-depth,depth+e);
    at(0,0,z+t-.38)cylinder(d1=bore,d2=bore+.76,h=.4);}
}
module corners(){for(i=[-1,1],j=[-1,1])at(35.25*i,25.65*j)children();}
module rail_points(){for(x=[4.4,24.7],j=[-1,1])at(x,Y+13.25*j)children();}
module sw_points(){for(i=[-1,1]) at(sx,sy+i*8.15)children();}
module shell(h){
  difference(){
    union(){
      taper(W,H,R,0,1.6,0,1.6);
      slab(W,H,R,1.58,h-1.96);
      taper(W,H,R,h-.4,0,.4,.4);
    }
    slab(W-2*wall,H-2*wall,R-wall,floor_z,h);
  }
}

// +Z of a port frame points OUT. X is width, Y is measured from the front.
module pc_frame(){at(W/2,Y+.016,usb_pc_z)rotate([90,0,90])children();}
module chg_frame(){at(u3+usb_dx,-H/2,usb_chg_z)rotate([90,0,0])children();}
module cut_port(w,h,r,g){
  assert(g>0 && r<=min(w,h)/2);
  slab(w+2*g,h+2*g,r+g,-3,3.2);
  taper(w+2*g,h+2*g,r+g,-.4,0,-.42,.42);
}
// Small exterior cable shoulder recess and inside relief for the short USB shell.
module chg_cut(){
  at(0,0,-.95)cut_port(chg_w,chg_h,chg_r,chg_gap);
  taper(14.4,8,2.4,-.955,0,-.55,.98);
}
module openings(){
  pc_frame()cut_port(pc_w,pc_h,pc_r,pc_gap);
  chg_frame()chg_cut();
}
module labels(){
  // Engraving on the edges, read with the screen facing up.
  at(W/2+.01,Y+11,8.7)rotate([90,0,90])rotate([0,0,180])
    linear_extrude(1,center=true)text("PC",size=2.55,font="Liberation Sans:style=Bold",halign="center",valign="center");
  at(u3+6,-H/2-.01,5.5)rotate([90,0,0])rotate([0,0,180])
    linear_extrude(1,center=true)text("CHG",size=2.45,font="Liberation Sans:style=Bold",halign="center",valign="center");
}
module inscription(t,x,y,size,depth=.46){
  at(x,y,-e)mirror([0,1,0])linear_extrude(depth+e)
    text(t,size=size,font="Liberation Sans:style=Bold",halign="center",valign="center");
}
module aperture(){
  at(X+screen_dx,Y){
    taper(34.15,18.42,2.7,-e,-1.45,0,1.48);
    slab(34.15,18.42,2.7,1.43,2);
  }
  // Radial slot pattern over a short plenum. Central opening aligned with port.
  at(mx,my){
    for(i=[-3:3])at(i*2.05,0)slab(1.16,11.8-abs(i)*2.68,.58,-e,3);
    disk(11.1,1.3,1);
  }
  at(sx,sy){
    disk(9.8+2*button_gap,-e,3);
    at(0,0,-e)cylinder(d1=14.6,d2=9.8+2*button_gap,h=1.68);
  }

  openings();labels();
  // Local inside clearance for the PCB edge and the screen ribbon fold.
  at(38.1,Y)block(1.55,21.1,1.99,6.0);
  at(38.35,Y-.6)block(2.16,13.4,1.99,5.05);
  at(X+11.15,-22,7.89)rotate([90,0,0])cylinder(d=2.7,h=10);
  leds()disk(led_d,-e,2.1);
  // Heat escapes through narrow slots in the upper edge beside CHG.
  for(i=[0:3])at(u3+5.25+2.55*i,-29,10.15)rotate([90,0,0])slab(1.25,3.5,.6,-2,4);
}
module face_posts(){
  corners() {
    // one insert-free screw tunnel at each corner
    difference(){
      union(){disk(6.6,1.9,split-1.9);disk(4.5,split-.1,1.1);}
      disk(pilot,3.2,split+1);
      at(0,0,split+.5)cylinder(d1=pilot,d2=pilot+1,h=.52);
    }
  }
  rail_points()tube(4.7,1.9,lip_z-1.9,pilot,6.6);
}

module display_cradle(){
  for(j=[-1,1]){
    at(15.6,Y+j*(10.17+fit+.7))block(13,1.4,1.9,5.1);
    // Installation clearance for a 2.3 mm slide towards the port.
    at(-.82,Y+j*5.8)block(.8,5,1.9,6.3);
  }
}
module rail(){
  difference(){
    union(){
      at(14.55,0)slab(25.2,4.85,2.3,0,rail_t);
      hull(){at(4.4,0)disk(3.9,0,rail_t);at(X-16.215,-6.61)disk(3.9,0,rail_t);}
      hull(){at(24.7,0)disk(3.9,0,rail_t);at(30,-5.09)disk(3.9,0,rail_t);}
      hull(){for(x=[30,X+15.785])at(x,-5.09)disk(3.9,0,rail_t);}
    }
    for(x=[4.4,24.7])at(x,0)disk(2.4,-e,rail_t+2*e);
  }
}
module rails(){for(j=[-1,1])at(0,Y+j*13.25,lip_z)scale([1,j,1])rail();}
module mic_holder(){
  at(mx,my)difference(){
    disk(17.6,1.9,3.8);disk(14+2*fit,1.8,5);
    for(j=[-1,1])at(j*8,0)block(6,5.4,1.8,5);
  }
}

// Removable carrier. Slotted holes give 2.4 mm of longitudinal adjustment.
// Tape bonds to the flat insulated rear of the board. Leave room at the pads.
bx=-25.4; by=[-23.25,2.2]; bridge_z=u3_z+chg_pcb+chg_tape; bridge_t=1.65;
assert(bridge_z+bridge_t<cell_z-1);
module bridge(){
  pad_l=17;
  difference(){
    union(){
      at(u3,cy)slab(11.4,pad_l,1.4,0,bridge_t);
      for(i=[0,1])hull(){
        at(bx,by[i])slab(5.3,7.4,2.5,0,bridge_t);
        at(u3-3.1,cy+(i==0?-1:1)*(pad_l/2-2.7))disk(5.1,0,bridge_t);
      }
    }
    for(y=by)at(bx,y)slab(2.4,4.8,1.2,-e,bridge_t+.1);
  }
}
module seated_bridge(){at(0,0,bridge_z)bridge();}
module power_trays(){
  for(y=by)at(bx,y)tube(4.7,1.9,bridge_z-1.9,pilot,5.7);
}
module front(){
  difference(){
    union(){
      shell(split);face_posts();display_cradle();mic_holder();
      power_trays();
      sw_points()tube(4.2,1.9,seat-1.9,pilot,3.9);
      at(sx,sy)difference(){
        disk(15.7,1.9,seat-1.9); disk(13,1.8,seat+1);
        for(i=[-1,1])at(0,i*8.15)disk(3.4,1.8,seat+1);
      }
    }
    aperture();
  }
}
// Face-down button, 5.6 mm free stem above switch body, 1.8 mm latch stroke.
module button(){
  difference(){
    union(){
      at(0,0,0)cylinder(d1=8.9,d2=9.8,h=.45);
      disk(9.8,.43,1.67);disk(12,2.08,1.07);
      slab(5.5,4.5,.7,3.05,1.2);
    }
    block(key_w,key_d,1.75,4);
    // Recessed IEC power mark.
    difference(){
      disk(5.6,-e,.55);disk(4.05,-.05,.7);
      at(0,-2.5)block(2.45,3,-.05,.8);
    }
    at(0,-1.65)slab(.84,3.15,.41,-e,.55);
  }
}
// Switch carrier sits on the retaining ring. Bridge fits BETWEEN the two rows.
module socket(){
  difference(){
    union(){
      slab(11.3,11.3,1.7,0,shoulder-seat);block(16.3,4.3,0,shoulder-seat);
      for(i=[-1,1])at(i*8.15,0)disk(2*2.15,0,shoulder-seat);
    }
    block(6.55,6.1,-e,12);
    block(8+2*fit,8+2*fit,key_z-seat,12);
    for(i=[-1,1])at(i*8.15,0)disk(2.35,-e,12);
  }
}
module strap(){
  difference(){
    union(){block(16.3,3.2,0,2);for(i=[-1,1])at(i*8.15,0)disk(4.3,0,2);}
    for(i=[-1,1])at(i*8.15,0)disk(2.35,-e,2.1);
  }
}

module back(){
  h=D-split;
  difference(){
    union(){
      shell(h);
      corners()disk(6.6,1.9,h-1.9);
      // Top edge of the pouch located by the wall. Open left end for leads.
      for(x=[-17,7,23])at(x,-cell_y-cell_h/2-1.2)slab(8,1.35,.65,1.9,2.6);
      for(i=[-1,1])at(cell_x+i*(cell_w/2+1.4),-cell_y-2)slab(1.4,15,.65,1.9,2.6);
    }
    corners(){
      disk(2.5,-e,h+1);disk(4.65,-e,2.15);disk(5.1,h-1.28,1.4);
    }
    for(i=[-1,1])at(i*34.7,0)slab(4.7,32,2.3,-e,.65);
  }
}
module rear_placed(){at(0,0,D)rotate([180,0,0])back();}
module seated_button(travel=press){at(sx,sy,.15+travel)button();}
module seated_socket(){at(sx,sy,seat)rotate([0,0,90])socket();}
module seated_strap(){at(sx,sy,shoulder)rotate([0,0,90])strap();}

// Dimensional proxies. U1's datum is the middle of the PCB outline.
module display(){
  at(X,Y){
    color("#131c24")slab(36.28,19.39,3.3,2.15,1.46);
    color("#13222c")at(screen_dx,0)slab(32.352,17.389,2.65,2.142,.1);
    color("#253545")slab(36.387,20.337,2.9,6.45,.8);
    color("#43372b")at(18.35,-.65)block(.95,12.46,2.5,3.98);
    for(j=[-1,1]){
      color("#454853")at(11.15,j*9.535)block(4.55,3.65,6.86,2.2);
      color("#bd9359")at(-16.215,j*6.64)disk(3.5,3.6,6.15);
      color("#bd9359")at(15.785,j*8.16)disk(3.5,3.6,6.15);
    }
    color("#8995a0")at(7.5,0)block(5.5,11.4,7.25,2.6);
    color("#303038")at(-7,0)block(5,5,7.25,1);
  }
  color("silver")pc_frame()slab(pc_w,pc_h,pc_r,-7.77,7.531);
}
module mic(){
  at(mx,my){
    color("#282a2e")difference(){disk(14,2.4,1.5);disk(1.8,2,3);}
    color("silver")block(4,3.5,3.9,1.5);
  }
}

module charger(){
  color("#18653e")at(u3,cy)block(board_w,board_l,u3_z,chg_pcb);
  color("silver")chg_frame()slab(chg_w,chg_h,chg_r,-6.6-port_inset,6.6);
  at(u3,cy){
    // Both output sockets remain on the board. Solder to pads without plugs.
    for(p=[[-5.15,board_l/2-4],[5.15,board_l/2-4],[5.15,-board_l/2+4]])
      color("ivory")at(p[0],p[1])block(9,8,u3_z-6.5,6.52);
    color("#424b47")at(0,-7.9)block(7.5,7.5,u3_z-4.8,4.82);
    color("#25292c")at(-4.2,.3)block(6.5,6,u3_z-2,2.02);
    color("#25292c")at(3.1,-.8)block(6.5,5.8,u3_z-2.7,2.72);
    color("silver")at(1.7,7.8)disk(6.6,u3_z-7.7,7.72);
  }
}
// 13 x 7 cable shoulders stop at the case. Each probe reaches the can face.
module plug_pc(){
  pc_frame(){slab(13,7,2,.01,12);slab(8.25,2.4,1.05,-.239,.3);}
}
module plug_chg(){
  chg_frame(){
    slab(13,7,2,-.93,12);
    slab(6.8,1.8,.25,-port_inset,port_inset+.1);
  }
}
module switch_body(travel=press){
  at(sx,sy)rotate([0,0,90]){
    color("#cdd0d1")block(8,8,key_z,8.1);
    color("#1773aa")block(2,3,1.9+travel,5.6-travel);
    for(i=[-1:1],j=[-1,1])color("silver")at(i*2.5,j*3)block(.65,.5,shoulder,3.6);
  }
}
module battery(){
  color("#bdc6c8")at(cell_x,cell_y)slab(cell_w,cell_h,2,cell_z,cell_t);
}
module jst(){color("white")at(12,16)block(17,7,6.45,7);}
module screw_heads(){
  color("#777b7e"){rail_points()disk(4,lip_z+rail_t,1.55);sw_points()disk(4,shoulder+2,1.55);
  for(y=by)at(bx,y)disk(4,bridge_z+bridge_t,1.55);}
}
module electronics(){display();mic();charger();switch_body();battery();jst();}
module assembly(g){
  color(face)front();
  at(0,0,g*.25){display();mic();charger();jst();}
  color(hot)at(0,0,g*.23)seated_button();
  color(base)at(0,0,g*.48)seated_socket();
  at(0,0,g*.72)switch_body();
  color(base)at(0,0,g*.94){seated_strap();rails();seated_bridge();}
  at(0,0,g*1.08)screw_heads();
  at(0,0,g*1.35)battery();
  color(base)at(0,0,g*1.85)rear_placed();
}


module ports(){
  difference(){
    union(){
      slab(42,12,1.8,0,1.8);
      at(0,-5)block(40,2,1.7,split-1.7);
    }
    at(-10,-6,usb_pc_z)rotate([90,0,0])cut_port(pc_w,pc_h,pc_r,pc_gap);
    at(10,-6,usb_chg_z)rotate([90,0,0])chg_cut();
    inscription("PC",-10,0,3);
    inscription("CHG",10,0,3);
  }
}
module coupon(){
  difference(){
    union(){
      slab(51,22,3,0,2);
      at(-15,0)difference(){disk(15.7,1.9,4.3);disk(13,1.8,5);}
      for(i=[-1:1]) at(0,i*6)disk(5.1,1.9,6.1);
      at(19,0)block(2,22,1.9,split-1.9);
    }
    at(-15,0){
      disk(9.8+2*button_gap,-e,4);
      at(0,0,-e)cylinder(d1=14.6,d2=9.8+2*button_gap,h=1.68);
    }
    for(i=[-1:1])at(0,i*6)disk(pilot+i*.1,1.9,7);
    at(20,0,usb_pc_z)rotate([90,0,90])cut_port(pc_w,pc_h,pc_r,pc_gap);
    for(i=[-1:1])inscription(str(pilot+i*.10),7,6*i,2.2);
  }
}
// Optional desktop cradle. Print two side profiles, long flat side on bed.
tilt=25;
foot_gap=0.70;
function seat2(u,v)=[u*cos(tilt)+v*sin(tilt),4+(D+foot_gap-u)*sin(tilt)+v*cos(tilt)];
module foot(){
  a=-foot_gap; b=D+foot_gap;
  linear_extrude(10)
    offset(r=1.2)offset(delta=-1.2)
      difference(){
        polygon([[-11,0],[50,0],seat2(b+6,23),seat2(b,23),seat2(b,0),
                 seat2(a,0),seat2(a,6.4),seat2(a-4.3,6.4)]);
        offset(r=1.3)polygon([[30,4.7],[42,4.7],[34,14]]);
        offset(r=1.2)polygon([[-4.5,4.8],[9,4.8],[-1,9]]);
      }
}
module desk(){
  for(i=[-1,1])color(base)at(i*14-5,0)rotate([90,0,90])foot();
  q=seat2(0,H/2);
  at(0,q[0],q[1])rotate([-90-tilt,0,0])assembly(0);
}
// Slide over the lower edge with SW1 off. Side profile lies on the print bed.
// The raised bridge clears the cap along the entire insertion path.
guard_gap=0.30;
module guard(){
  a=5.2-guard_gap;
  b=5.2+D+guard_gap;
  difference(){
    linear_extrude(20)offset(r=.85)offset(delta=-.85)
      polygon([[-23,0],[2.5,0],[2.5,b+2.35],[-20,b+2.35],[-20,b],
               [0,b],[0,a],[-5.3,a],[-5.3,2.3],[-23,2.3]]);
    at(-13.4,.46,10)rotate([90,0,0])rotate([0,0,90])
      linear_extrude(.48)text("OFF",size=4.4,font="Liberation Sans:style=Bold",
                              halign="center",valign="center");
  }
}
module seated_guard(){at(sx-10,H/2,-5.2)rotate([90,0,90])guard();}
module plate(){
  at(0,-36)front();at(0,36)back();
  at(-17,78)rail();at(-17,92)rail();
  at(-32,75)button();at(53,99)bridge();at(-31,88)socket();at(-2,111)rotate([0,0,90])strap();
}
if(part=="ports")ports();
else if(part=="bridge")bridge();

else if(part=="front")front();
else if(part=="back")back();
else if(part=="button")button();
else if(part=="socket")socket();
else if(part=="strap")strap();
else if(part=="rail")rail();
else if(part=="plate")plate();
else if(part=="coupon")coupon();
else if(part=="foot")foot();
else if(part=="desk")desk();
else if(part=="guard")guard();
else if(part=="guarded"){assembly(0);color(base)seated_guard();}
else if(part=="assembly")assembly(0);
else if(part=="exploded")assembly(18);
else if(part=="hardware")electronics();
else assert(false,"Unknown part");
