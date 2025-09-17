// Zombie Portal


#include "Requirements.as"
#include "ShopCommon.as";
#include "Descriptions.as";
#include "WARCosts.as";
#include "CheckSpam.as";

shared class Loot
{
    string name; 
    int rarity;
    int quantity;
};

f32 openHealth = 1.0f; //health of wooden chest when it will be opened     0.5f = 1 heart
int itemVelocity = 2.0f; //how far item will fly from from the chest on open
bool button = true; //open chest by button (hold E) or by hit

void onInit(CBlob@ this)
{
  //this.set_TileType("background tile", CMap::tile_wood_back);
  //this.getSprite().getConsts().accurateLighting = true;

  this.Tag("ZombiePortalz"); //HOPEFULLY YOU STOPPED DISAPPEARING - Tsilliev
  this.getSprite().SetZ(-50); //background
  CSpriteLayer@ portal = this.getSprite().addSpriteLayer("portal", "ZombiePortal.png" , 64, 64, -1, -1);
  CSpriteLayer@ lightning = this.getSprite().addSpriteLayer("lightning", "EvilLightning.png", 32, 32, -1, -1);
  Animation@ anim = portal.addAnimation("default", 0, true);
  Animation@ lanim = lightning.addAnimation("default", 4, false);
  for (int i = 0; i < 7; i++) lanim.AddFrame(i * 4);
  Animation@ lanim2 = lightning.addAnimation("default2", 4, false);
  for (int i = 0; i < 7; i++) lanim2.AddFrame(i * 4 + 1);
  anim.AddFrame(1);
  portal.SetRelativeZ(1000);
  //	portal.SetOffset(Vec2f(0,-24));
  //	lightning.SetOffset(Vec2f(0,-24));
  this.getShape().getConsts().mapCollisions = false;
  this.set_bool("portalbreach", false);
  this.set_bool("portalplaybreach", false);
  this.SetLight(false);
  this.SetLightRadius(64.0f);
  this.Tag("builder always hit");
}

void onDie(CBlob@ this)
{
  server_DropCoins(this.getPosition() + Vec2f(0, -32.0f), 1000);
  {
  
	addLoot(this, "whitepage", 0, 1);
	
	
	int r = XORRandom(5);
	if (r == 1)
	{
		server_CreateBlob("reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhgjlkjklj", this.getTeamNum(), this.getPosition());
		server_CreateBlob("horror", this.getTeamNum(), this.getPosition());
		server_CreateBlob("horror", this.getTeamNum(), this.getPosition());
		client_AddToChat("A strange portal appears in the world.", SColor(255, 255, 0, 0));
	}
	else if (r == 2)
	{
		server_CreateBlob("digger", this.getTeamNum(), this.getPosition());
		server_CreateBlob("horror", this.getTeamNum(), this.getPosition());
		server_CreateBlob("zombieknight", this.getTeamNum(), this.getPosition());
	}
	else if (r == 3)
	{
		server_CreateBlob("horror", this.getTeamNum(), this.getPosition());
		server_CreateBlob("digger", this.getTeamNum(), this.getPosition());
	}
	else if (r == 4)
		server_CreateBlob("hayrock", this.getTeamNum(), this.getPosition());
		server_CreateBlob("pankou", this.getTeamNum(), this.getPosition());	
		server_CreateBlob("pankou", this.getTeamNum(), this.getPosition());	
	}	
}

void onTick(CBlob@ this)
{
  //int spawnRate = 16 + (184 * this.getHealth() / 42.0); tsilliev - was glitching portals?
  int spawnRate = 16 + (4 * this.getHealth());
  if (getGameTime() % spawnRate == 0 && this.get_bool("portalbreach")) {
    this.getSprite().PlaySound("Thunder");
    CSpriteLayer@ lightning = this.getSprite().getSpriteLayer("lightning");
    if (XORRandom(4) > 2)
      lightning.SetAnimation("default");
    else
      lightning.SetAnimation("default2");
    //lightning.SetFrame(0);
  }

  if (this.get_bool("portalplaybreach")) {
    this.getSprite().PlaySound("PortalBreach");
    this.set_bool("portalplaybreach", false);
    this.SetLight(true);
    this.SetLightRadius(64.0f);
  }

  if (!getNet().isServer())
    return;

  int num_zombies = getRules().get_s32("num_zombies");
  //int num_zombies = 40;
  if (this.get_bool("portalbreach")) {
    if ((getGameTime() % spawnRate == 0) && num_zombies < 100) {
      CBlob@[] blobs;
      getMap().getBlobsInRadius(this.getPosition(), 250, @blobs);
      if (blobs.length == 0) return;

      Vec2f sp = this.getPosition();
      int r = XORRandom(9);
      int rr = XORRandom(8);
      if (r == 8 && rr < 8)
        server_CreateBlob("wraith", -1, sp);
      else if (r == 7 && rr < 22)
        server_CreateBlob("zombieknight", -1, sp);
      else if (r==6)
        server_CreateBlob("zombie", -1, sp);
      else if (r>=3)
        server_CreateBlob("pbrute", -1, sp);
      else
        server_CreateBlob("pcrawler", -1, sp);

      if ((r == 7 && rr < 12) || (r == 8 && rr < 8) || (r < 7)) {
        num_zombies++;
        getRules().set_s32("num_zombies", num_zombies);
      }
    }
  } else {
    if (getGameTime() % 600 == 0)
	{
      Vec2f sp = this.getPosition();
	  
	  
      CBlob@[] blobs;
      this.getMap().getBlobsInRadius(sp, 64, @blobs);
      for (uint step = 0; step < blobs.length; ++step)
	  {
	  
        CBlob@ other = blobs[step];
        if (other.hasTag("survivorplayer")) {
          this.set_bool("portalbreach", true);
          this.set_bool("portalplaybreach", true);
          this.Sync("portalplaybreach", true);
          this.Sync("portalbreach", true);
        }
      }
    }
  }
}

void GetButtonsFor(CBlob@ this, CBlob@ caller)
{
 this.set_bool("shop available", this.isOverlapping(caller) /*&& caller.getName() == "undeadbuilder"*/ );
}

void addLoot(CBlob@ this, string NAME, int RARITY, int QUANTITY)
{    
    if (!this.exists("loot"))
    {
        Loot[] loot;
        this.set( "loot", loot );
    }

    Loot l;
    l.name = NAME;
    l.rarity = RARITY;
    l.quantity = QUANTITY;

    this.push("loot", l);
}