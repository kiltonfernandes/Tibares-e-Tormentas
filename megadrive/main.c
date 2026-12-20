/* Original 68000 cartridge edition. No OS, no external game assets. */
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;
typedef signed short s16;
#define W16(a) (*(volatile u16*)(a))
#define W32(a) (*(volatile u32*)(a))
#define W8(a) (*(volatile u8*)(a))
#define VDPD W16(0xC00000)
#define VDPC W16(0xC00004)
#define CTRL W32(0xC00004)
#define GRID 6
#define U 9
#define UP 1
#define DOWN 2
#define LEFT 4
#define RIGHT 8
#define B 16
#define C 32
#define A 64
#define START 128

typedef struct {u16 x,y,hp,maxhp,mp,ac,attack,reach,speed,role,init;} Unit;
typedef struct {
    Unit unit[U];
    u16 board[36], order[U], tx,ty,turn,round,phase,moved,acted,count,quest,loc,problem,client,seed,roll,success,log,last,selected;
    u16 reachmap[36];
} State;
#define S ((State*)0xFF0000)
#include "font.h"

static const char *const quests[]={"A CAIXA TROCADA","O SINO SUMIU","O MAPA DAS DIVIDAS","O BARRIL ERRANTE","O BANQUETE PERDIDO","CARTAS NA CHUVA"};
static const char *const goals[]={"RECUPERE OS REMEDIOS.","RECUPERE O SINO.","RECUPERE O LIVRO.","LIBERTE A CRIATURA.","RESGATE AS PROVISOES.","RECUPERE AS CARTAS."};
static const char *const places[]={"CAIS DAS LANTERNAS","MERCADO DO SINO","BECO DOS OLEIROS","PATIO DA ESTALAGEM","ARMAZEM ANTIGO","ESCADARIA DO POCO"};
static const char *const clients[]={"BENTA","NILO","MIRA","OLAVO","IRIA","ZECA"};
static const char *const problems[]={"CHUVA APAGA PEGADAS.","INFORMANTE ASSUSTADO.","GUARDA OCUPADA.","TESTEMUNHA SE ENGANA."};
static const char *const endings[]={"REMEDIOS ENTREGUES!","O SINO VOLTOU A TOCAR!","DIVIDAS FALSAS CANCELADAS!","A CRIATURA ESTA LIVRE!","BANQUETE SALVO!","CARTAS ENTREGUES!"};
static const char *const roles[]={"GUERREIRO","LADINO","MAGO","CLERIGO","INIMIGO"};
static const char *const skills[]={"GOLPE PESADO","GOLPE FURTIVO","DARDO ARCANO","CURAR FERIDAS"};
static const char *const logs[]={"ESCOLHA UMA CELULA","MOVIDO","ACERTO","ERROU","FORA DE ALCANCE","SEM PM","CURADO","INIMIGO AVANCA","TURNO ENCERRADO","ALVO INVALIDO","TESTE DO MESTRE"};
static const u16 palette[]={0x0020,0x0EEE,0x0A84,0x06AE,0x0446,0x0EAA,0x02A4,0x006E,0x0CCE,0x0A68,0x04C4,0x0E42,0x088A,0x0668,0x0AAA,0x0EC8};

static void vreg(u16 r,u16 v){VDPC=0x8000|(r<<8)|v;}
static void vram(u16 offset){CTRL=0x40000000u|((u32)(offset&0x3FFF)<<16)|((u32)offset>>14);}
static void cram(u16 offset){CTRL=0xC0000000u|((u32)offset<<16);}
static void tile(u16 x,u16 y,u16 ch,u16 pal){vram((u16)(0xC000+(y<<7)+(x<<1)));VDPD=(u16)(ch|(pal<<13));}
static void text(u16 x,u16 y,const char *t,u16 pal){
    vram((u16)(0xC000+(y<<7)+(x<<1)));
    while(*t){VDPD=(u16)((u8)*t|(pal<<13));t++;}
}
static void number(u16 x,u16 y,u16 n,u16 pal){
    u16 tens=0;
    while(n>=10){n-=10;tens++;}
    tile(x,y,'0'+tens,pal);tile(x+1,y,'0'+n,pal);
}
static void clear(void){u16 n; vram(0xC000);for(n=0;n<2048;n++)VDPD=0;}
static void graphics(void){
    const u8 regs[]={0x04,0x04,0x30,0x3C,0x07,0x78,0x00,0x00,0x00,0x00,0xFF,0x00,0x81,0x3F,0x00,0x02,0x01,0x00,0x00};
    u16 i,j,k;
    if(W8(0xA10001)&15)W32(0xA14000)=0x53454741;
    (void)VDPC;
    for(i=0;i<19;i++)vreg(i,regs[i]);
    vram(0);for(i=0;i<32768u;i++)VDPD=0;
    cram(0);for(j=0;j<4;j++)for(i=0;i<16;i++){u16 p=palette[i];if(i==1){if(j==1)p=0x04CE;if(j==2)p=0x006E;if(j==3)p=0x0EC8;}if(j==2&&i==10)p=0x006E;VDPD=p;}
    CTRL=0x40000010;for(i=0;i<40;i++)VDPD=0;
    vram(0);
    for(i=0;i<96;i++)for(j=0;j<8;j++){
        u32 pixels=0;u8 bits=font[i][j];
        for(k=0;k<8;k++){pixels<<=4;if(bits&0x80)pixels|=1;bits<<=1;}
        W32(0xC00000)=pixels;
    }
    /* Tile 96 to 100: small original faces/helmets. */
    for(i=0;i<5;i++)for(j=0;j<8;j++){
        u32 pix=0;
        for(k=0;k<8;k++){
            u16 color=0;
            if(j==0 && k>=2 && k<=5)color=4+i;
            if(j>=1&&j<=4&&k>=1&&k<=6)color=(j==2&&(k==2||k==5))?4:5;
            if(j>=5&&k>=1&&k<=6)color=6+i;
            if(j==7&&(k==3||k==4))color=0;
            pix=(pix<<4)|color;
        }
        W32(0xC00000)=pix;
    }
    W8(0xA10009)=0x40; W8(0xA10003)=0x40;
    vreg(1,0x44);
}
static void frame(void){while(VDPC&8){}while(!(VDPC&8)){}}
static u16 pad(void){
    u8 lo,hi; W8(0xA10003)=0x40; __asm__ volatile("nop\nnop\nnop\nnop"); hi=(u8)~W8(0xA10003);
    W8(0xA10003)=0;__asm__ volatile("nop\nnop\nnop\nnop");lo=(u8)~W8(0xA10003);
    W8(0xA10003)=0x40;return (hi&63)|((lo&48)<<2);
}
u32 __mulsi3(u32 a,u32 b){volatile u32 result=0;while(b){if(b&1)result+=a;a<<=1;b>>=1;}return result;}
static u16 rnd(u16 n){u16 x=S->seed; x^=(u16)(x<<7);x^=(x>>9);x^=(u16)(x<<8);S->seed=x?x:17;return (u16)(((u32)x*n)>>16);}
static u16 index_of(u16 x,u16 y){return (y<<2)+(y<<1)+x;}
static u16 dist(u16 ax,u16 ay,u16 bx,u16 by){return (ax>bx?ax-bx:bx-ax)+(ay>by?ay-by:by-ay);}
static s16 occupied(u16 x,u16 y){u16 i;for(i=0;i<S->count;i++)if(S->unit[i].hp&&S->unit[i].x==x&&S->unit[i].y==y)return (s16)i;return -1;}
static void begin_story(void){S->quest=rnd(6);S->loc=rnd(6);S->client=rnd(6);S->problem=rnd(4);S->phase=1;}
static void make_unit(u16 i,u16 x,u16 y,u16 hp,u16 mp,u16 ac,u16 attack,u16 reach,u16 speed,u16 role){
    Unit *u=&S->unit[i];u->x=x;u->y=y;u->hp=hp;u->maxhp=hp;u->mp=mp;u->ac=ac;u->attack=attack;u->reach=reach;u->speed=speed;u->role=role;u->init=rnd(20);
}
static void turn_start(void);
static void fight(void){
    u16 i,j,x,y,t;
    S->count=S->success?7:9;S->round=1;S->turn=0;S->phase=2;
    for(y=0;y<6;y++)for(x=0;x<6;x++)S->board[index_of(x,y)]=(x==2&&y!=2&&y!=3&&rnd(4)==0)?2:((x==3&&rnd(4)==0)?1:0);
    make_unit(0,0,1,27,5,15,6,1,3,0);
    make_unit(1,0,2,21,5,14,5,1,4,1);
    make_unit(2,0,3,17,8,11,4,4,3,2);
    make_unit(3,0,4,24,8,14,4,1,3,3);
    for(i=4;i<S->count;i++)make_unit(i,5,i-4,10+(i-4)*2,0,12,3,(i==4)?3:1,2,4);
    for(i=0;i<S->count;i++)S->order[i]=i;
    for(i=1;i<S->count;i++)for(j=i;j>0&&S->unit[S->order[j]].init>S->unit[S->order[j-1]].init;j--){t=S->order[j];S->order[j]=S->order[j-1];S->order[j-1]=t;}
    S->log=0;turn_start();
}
static u16 finished(void){u16 i,h=0,e=0;for(i=0;i<S->count;i++)if(S->unit[i].hp){if(i<4)h++;else e++;}if(!h||S->round>25){S->phase=4;return 1;}if(!e){S->phase=3;return 1;}return 0;}
static void hit(Unit *a,Unit *b,u16 skill){u16 r=rnd(20)+1;u16 damage=rnd(6)+3+(skill?4:0);
    if((skill&&a->role==2)||(r!=1&&(r==20||r+a->attack>=b->ac))){if(r==20)damage+=damage;b->hp=b->hp>damage?b->hp-damage:0;S->log=2;S->last=damage;}else S->log=3;
}
static void map_reachable(Unit *u){
    u16 i,layer,x,y,d,n;
    for(i=0;i<36;i++)S->reachmap[i]=99;
    S->reachmap[index_of(u->x,u->y)]=0;
    for(layer=0;layer<u->speed;layer++)for(y=0;y<6;y++)for(x=0;x<6;x++){
        i=index_of(x,y);if(S->reachmap[i]!=layer)continue;
        for(d=0;d<4;d++){
            s16 px=(s16)x+(d==0?1:d==1?-1:0),py=(s16)y+(d==2?1:d==3?-1:0);
            if(px<0||px>=6||py<0||py>=6)continue;n=index_of((u16)px,(u16)py);
            if(S->reachmap[n]!=99||S->board[n]==2||occupied((u16)px,(u16)py)>=0)continue;
            S->reachmap[n]=layer+1;
        }
    }
}
static void enemy(Unit *e){
    u16 j,best=99,who=0,x,y,bd,ox=e->x,oy=e->y;
    for(j=0;j<4;j++)if(S->unit[j].hp){u16 d=dist(e->x,e->y,S->unit[j].x,S->unit[j].y);if(d<best){best=d;who=j;}}
    Unit *t=&S->unit[who];
    if(best>e->reach){map_reachable(e);bd=best;
        for(y=0;y<6;y++)for(x=0;x<6;x++){u16 n=index_of(x,y),d=dist(x,y,t->x,t->y);if(S->reachmap[n]<=e->speed&&d<bd){bd=d;ox=x;oy=y;}}
        e->x=ox;e->y=oy;S->log=7;
    }
    if(dist(e->x,e->y,t->x,t->y)<=e->reach)hit(e,t,0);
}
static void advance(void){S->turn++;if(S->turn>=S->count){S->turn=0;S->round++;}}
static void turn_start(void){
    while(!finished()){
        u16 i=S->order[S->turn];Unit *u=&S->unit[i];
        if(!u->hp){advance();continue;}
        if(i>=4){enemy(u);advance();continue;}
        S->moved=0;S->acted=0;S->tx=u->x;S->ty=u->y;map_reachable(u);return;
    }
}
static void endturn(void){S->log=8;advance();turn_start();}
static void act(u16 button){
    Unit *u=&S->unit[S->order[S->turn]];
    s16 target=occupied(S->tx,S->ty);u16 d=dist(u->x,u->y,S->tx,S->ty);
    if(button==A&&!S->moved){
      if(target<0&&S->reachmap[index_of(S->tx,S->ty)]<=u->speed){u->x=S->tx;u->y=S->ty;S->moved=1;S->log=1;}else S->log=4;
    }else if((button==B||button==C)&&!S->acted){
      u16 r=u->reach,skill=(button==C);
      if(skill&&u->mp<2){S->log=5;return;}if(skill&&u->role>=2)r=4;
      if(target<0||d>r){S->log=4;return;}
      if(skill&&u->role==3&&target<4){
        Unit *t=&S->unit[target];u16 h=t->hp+8;t->hp=h<t->maxhp?h:t->maxhp;S->log=6;S->last=8;
      }else if(target>=4)hit(u,&S->unit[target],skill);else{S->log=9;return;}
      if(skill)u->mp-=2;S->acted=1;
    }
    if(!finished()&&S->moved&&S->acted)endturn();
}
static void battle_screen(void){
    u16 x,y,p,xx,yy,idx,i; s16 at;Unit *u=&S->unit[S->order[S->turn]];
    text(1,1,places[S->loc],1);text(29,1,"ROD",1);number(33,1,S->round,1);
    for(y=0;y<6;y++)for(x=0;x<6;x++){
        idx=index_of(x,y);xx=11+(x<<1)-(y<<1);yy=5+x+y;at=occupied(x,y);p=0;
        if(!S->moved&&S->reachmap[idx]<=u->speed)p=3;
        if(x==S->tx&&y==S->ty)p=1;
        tile(xx-1,yy,'<',p);tile(xx+1,yy,'>',p);
        if(at>=0)tile(xx,yy,96+S->unit[at].role,at<4?3:2);else tile(xx,yy,S->board[idx]==2?'#':S->board[idx]==1?'^':'.',p);
    }
    text(25,4,"VEZ DE:",1);text(25,6,roles[u->role],3);
    text(25,8,"PV:",0);number(29,8,u->hp,0);text(25,9,"PM:",0);number(29,9,u->mp,0);
    text(25,11,"ALC:",0);number(30,11,u->reach,0);
    text(25,13,"MOV:",0);number(30,13,u->speed,0);text(25,15,"TESTE D20:",0);number(36,15,S->roll,3);
    text(1,17,"GRUPO: PV       VERMELHO = INIMIGO",0);
    for(i=0;i<4;i++){tile(1+(i<<3),18,96+i,3);number(3+(i<<3),18,S->unit[i].hp,3);}
    text(1,20,"A MOVER   B ATACAR   C PODER",1);
    text(1,21,"START ENCERRA TURNO / SETAS CURSOR",1);
    text(1,23,"PODER: ",0);text(8,23,skills[u->role],3);
    text(1,25,logs[S->log],1);if(S->log==2||S->log==6)number(30,25,S->last,3);
}
static void render(void){
    clear();
    if(S->phase==0){
      text(8,5,"TIBARES & TORMENTAS",1);text(10,8,"CONTOS DE MALPETRIM",3);
      text(8,13,"ONE-SHOT PROCEDURAL",0);text(10,17,"START PARA JOGAR",1);
      text(8,23,"EDICAO MEGA DRIVE",0);
    }else if(S->phase==1){
      text(1,2,"MESTRE:",1);text(9,2,clients[S->client],3);text(1,5,quests[S->quest],1);
      text(1,8,places[S->loc],3);text(1,11,goals[S->quest],0);text(1,14,problems[S->problem],0);
      text(1,18,"A INVESTIGAR (INT +2)",1);text(1,20,"B NEGOCIAR (CAR +1)",1);
      text(1,24,"O TESTE MUDA O NUMERO DE INIMIGOS.",0);
    }else if(S->phase==2)battle_screen();
    else{
      if(S->phase==3){text(9,4,"VITORIA!",1);text(1,9,endings[S->quest],3);}
      else{text(9,4,"RECUADA...",1);text(1,9,"O GRUPO VOLTA PARA A ESTALAGEM.",3);}
      text(1,13,"START PARA UMA NOVA SESSAO",0);
    }
}
void start(void){
    u16 old=0,now,pressed,dirty=1;S->phase=0;S->seed=0x3819;graphics();render();
    for(;;){frame();now=pad();pressed=now&~old;old=now;if(!pressed){if(S->phase==0)S->seed++;continue;}
        if(S->phase==0||S->phase>=3){if(pressed&START)begin_story();}
        else if(S->phase==1){if(pressed&(A|B)){S->roll=rnd(20)+1+(pressed&A?2:1);S->success=S->roll>=11;fight();}}
        else {
          if((pressed&LEFT)&&S->tx>0)S->tx--;
          if((pressed&RIGHT)&&S->tx<5)S->tx++;
          if((pressed&UP)&&S->ty>0)S->ty--;
          if((pressed&DOWN)&&S->ty<5)S->ty++;
          if(pressed&START)endturn();else if(pressed&A)act(A);else if(pressed&B)act(B);else if(pressed&C)act(C);
        }
        dirty=1;if(dirty){render();dirty=0;}
    }
}
