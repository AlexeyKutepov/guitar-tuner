// Guitar tuner | electronics rev 04 | millimetres
// F5: installed components, F6: printable geometry. Export a single part via -D.
part = "exploded"; // [exploded,assembly,front,back,button,socket,strap,rail,plate,coupon,hardware,foot,desk,guard,guarded]
// XY seen from inside the face, looking at the PCB backs. +Y is the bottom edge.
fit = 0.30;          // clearance per side of PCB pockets
button_gap = 0.30;   // radial
pilot = 1.70;        // pilot for 2 mm thread-forming screws, verify on coupon
screen_dx = -0.85;   // active area relative to PCB centre
usb_pc_z = 8.3;      // socket centre measured from external front plane
usb_chg_z = 7.75;
usb_w = 13.8;        // includes plug overmould
usb_h = 7.6;
key_w = 3.4;
key_d = 2.4;
press = 0;           // [0:0.1:2.6]
$fn = $preview ? 32 : 56;
e=0.02;
W=88; H=64; R=7.6; D=23; wall=1.9; floor_z=2; split=12.8;
X=23.2; Y=-11; sx=-4.8; sy=18.6; mx=-21.8; my=-11;
u3=-27.85; u4=22.4; py=15;
cell_y=-11.85; cell_z=D-floor_z-0.5-5;
face=[0.89,0.875,0.81]; base=[0.11,0.15,0.18]; hot=[1,0.31,0.045];
lip_z=11.2; rail_t=1.8; seat=6.2; key_z=7.5; shoulder=15.6;
assert(cell_z>lip_z+rail_t+1 && usb_pc_z+usb_h/2<split);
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
module corners(){for(i=[-1,1],j=[-1,1])at(38.45*i,27.15*j)children();}
module rail_points(){for(x=[7.55,29.3],j=[-1,1])at(x,Y+13.55*j)children();}
module sw_points(){for(i=[-1,1]) at(sx,sy+i*8.6)children();}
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
// Rounded side openings. Top of the slot is open at the parting plane.
module port(side,y,z){
  at(side*43,y,z)rotate([0,90,0])slab(usb_h,usb_w,1.8,-3,6);
  at(side*43,y)block(6,usb_w,z,split-z+1);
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
    at(0,0,-e)cylinder(d1=13.7,d2=9.8+2*button_gap,h=1.68);
  }
  port(1,Y,usb_pc_z);
  port(-1,py,usb_chg_z);
  // BOOT pinhole on top, accessed with a blunt insulating probe.
  at(34.65,-29,usb_pc_z-.75)rotate([90,0,0])cylinder(d=2.7,h=6);
  inscription("PC",37.6,3.3,3);
  inscription("CHG",-35.7,4.2,2.8);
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
  // Glass faces the aperture. Keep solder side, flex and both tact switches clear.
  for(j=[-1,1]) {
    at(18.9,Y+j*(10.16+fit+.8))block(13,1.6,1.9,4.8);
    at(8.7,Y+j*(10.16+fit+.8))block(4,1.6,1.9,4.6);
    at(X-18.185-fit-.9,Y+j*5.8)block(1.8,6,1.9,6.5);
    at(X+18.185+fit+.7,Y+j*8.6)block(1.4,2.9,1.9,5.1);
  }
}
// Two identical rails bridge over the PCB edges. Pads bear only on brass pillars.
module rail(){
  difference(){
    union(){
      at(18.5,0)slab(26.9,5.0,2.35,0,rail_t);
      for(x=[7.55,38.9])hull(){
        at(min(x,29.3),0)disk(3.9,0,rail_t);
        at(x,-5.35)disk(3.9,0,rail_t);
      }
    }
    for(x=[7.55,29.3])at(x,0)disk(2.4,-e,rail_t+2*e);
  }
}
module rails(){for(j=[-1,1])at(0,Y+j*13.55,lip_z)scale([1,j,1])rail();}
module mic_holder(){
  at(mx,my)difference(){
    disk(17.6,1.9,3.8);disk(14+2*fit,1.8,5);
    for(j=[-1,1])at(j*8,0)block(6,5.4,1.8,5);
  }
}
// Underside support islands for insulating thermal tape. End fences take plug loads.
module power_tray(x,w){
  at(x,py){
    for(j=[-1,1]){
      at(0,j*4)block(w-10,5.5,1.88,2.22);
      at(0,j*(8.5+fit+.75))block(w-6,1.5,1.9,5.0);
    }
    if(x==u3) {
      at(w/2+fit+.95,0)block(1.9,6,1.9,4.6);
      for(j=[-1,1])at(-w/2-fit-.7,j*7.7)block(1.4,1.5,1.9,4.6);
    } else for(j=[-1,1])at(j*(w/2+fit+.65),0)block(1.3,4,1.9,4.5);
  }
}
module front(){
  difference(){
    union(){
      shell(split);face_posts();display_cradle();mic_holder();
      power_tray(u3,28);power_tray(u4,36);
      sw_points()tube(4.2,1.9,seat-1.9,pilot,3.9);
      at(sx,sy)difference(){
        disk(15.7,1.9,seat-1.9); disk(13,1.8,seat+1);
        for(i=[-1,1])at(0,i*8.6)disk(3.4,1.8,seat+1);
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
      disk(9.8,.43,3.47);disk(12,3.88,1.07);
      slab(5.5,4.5,.7,4.85,1.2);
    }
    block(key_w,key_d,3.55,4);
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
      slab(11.3,11.3,1.7,0,shoulder-seat);block(17.2,4.3,0,shoulder-seat);
      for(i=[-1,1])at(i*8.6,0)disk(2*2.15,0,shoulder-seat);
    }
    block(6.55,6.1,-e,12);
    block(8+2*fit,8+2*fit,key_z-seat,12);
    for(i=[-1,1])at(i*8.6,0)disk(2.35,-e,12);
  }
}
module strap(){
  difference(){
    union(){block(17.2,3.2,0,2);for(i=[-1,1])at(i*8.6,0)disk(4.3,0,2);}
    for(i=[-1,1])at(i*8.6,0)disk(2.35,-e,2.1);
  }
}
// Rear part is modelled in print orientation; assembly flips the local y axis.
module back(){
  h=D-split;
  difference(){
    union(){
      shell(h);
      corners()disk(6.6,1.9,h-1.9);
      // Low, interrupted guides around the protected pouch. Left end open for leads.
      for(j=[-1,1]) at(0,-cell_y+j*18.25)slab(53,1.4,.65,1.9,2.6);
      for(j=[-1,1])at(32.35,-cell_y+j*9)slab(1.5,9,.7,1.9,2.6);
      at(-32.35,-cell_y+7)slab(1.5,14,.7,1.9,2.6);
      // Light well aimed at the two charge-status LEDs.
      at(u3-1.1,-py+5.9)slab(12,5.0,2.2,1.95,6.6);
    }
    corners(){
      disk(2.5,-e,h+1);
      disk(4.65,-e,2.15);
      disk(5.1,h-1.28,1.4);
    }
    at(u3-1.1,-py+5.9)slab(9.3,3.2,1.5,-e,h+1);
    // short ribs between narrow slots above the charger
    for(i=[-2:2]) at(-26+i*3,-py-2)slab(1.35,7.6-abs(i)*.85,.66,-e,3);
    for(i=[-1,1])at(i*37,0)slab(4.7,32,2.3,-e,.65);
  }
}
module rear_placed(){at(0,0,D)rotate([180,0,0])back();}
module seated_button(travel=press){at(sx,sy,-1.65+travel)button();}
module seated_socket(){at(sx,sy,seat)rotate([0,0,90])socket();}
module seated_strap(){at(sx,sy,shoulder)rotate([0,0,90])strap();}
module display(){
  at(X,Y){
    color("#131c24")slab(36.28,19.39,3,2.15,1.46);
    color("#13222c")at(screen_dx,0)slab(32.352,17.389,2.65,2.142,.1);
    color("#253545")slab(36.37,20.32,2.9,5,1.6);
    color("silver")at(15.6,0)block(7.4,9,usb_pc_z-1.7,3.4);
    for(j=[-1,1]){
      color("#454853")at(11.45,j*10.45)block(4.5,2.6,6.6,2.1);
      for(i=[-15.98,15.78])color("#bd9359")at(i,j*8.16)disk(3.5,3.61,6.4);
    }
    color("#8995a0")at(6,0)block(6,11,6.6,1.8);
    color("#303038")at(-7,0)block(5,5,6.6,1);
  }
}
module mic(){
  at(mx,my){
    color("#282a2e")difference(){disk(14,2.4,1.5);disk(1.8,2,3);}
    color("silver")block(4,3.5,3.9,1.5);
  }
}
module charger(){
  at(u3,py){
    color("#165a85")block(28,17,4.6,1.6);
    color("silver")at(-11.25,0)block(8,9,usb_chg_z-1.55,3.1);
    color("#2e3439")block(5,4,6.2,1.9);
    for(i=[-3.1,1])color("#fea237")at(i,-7)block(2.4,1.5,6.2,1.2);
  }
}
module booster(){
  at(u4,py){
    color("#166690")block(36,17,4.6,1.6);
    color("#33343a")at(-6,2)disk(10,6.2,5);
    color("#2a77ba")at(6,-2)block(12,10,6.2,11);
    color("gold")at(10,-5)disk(2.3,17.2,1.4);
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
  color("#bdc6c8")at(0,cell_y)slab(62,34,2,cell_z,5);
}
module jst(){color("white")at(-19.5,0.5)block(17,7,6.45,7);}
module screw_heads(){
  color("#777b7e"){rail_points()disk(4,lip_z+rail_t,1.55);sw_points()disk(4,shoulder+2,1.6);}
}
module electronics(){display();mic();charger();booster();switch_body();battery();jst();}
module assembly(g){
  color(face)front();
  at(0,0,g*.25){display();mic();booster();charger();jst();}
  color(hot)at(0,0,g*.23)seated_button();
  color(base)at(0,0,g*.48)seated_socket();
  at(0,0,g*.72)switch_body();
  color(base)at(0,0,g*.94){seated_strap();rails();}
  at(0,0,g*1.08)screw_heads();
  at(0,0,g*1.35)battery();
  color(base)at(0,0,g*1.85)rear_placed();
}
// Placement sample: working cap seat, screw strip, side aperture.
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
      at(0,0,-e)cylinder(d1=13.7,d2=9.8+2*button_gap,h=1.68);
    }
    for(i=[-1:1])at(0,i*6)disk(pilot+i*.1,1.9,7);
    at(-24,0)port(1,0,usb_pc_z);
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
  at(-32,75)button();at(-31,88)socket();at(35,82)rotate([0,0,90])strap();
}
if(part=="front")front();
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
