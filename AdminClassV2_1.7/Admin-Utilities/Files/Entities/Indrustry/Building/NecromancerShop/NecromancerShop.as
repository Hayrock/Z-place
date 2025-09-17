// Necromancer Workshop

#include "Requirements.as";
#include "Requirements_Tech.as"
#include "ShopCommon.as";
#include "Descriptions.as";
#include "CheckSpam.as";



void onInit( CBlob@ this )
{	 
	this.set_TileType("background tile", CMap::tile_castle_back_moss);
	this.SetLight(true);
	this.SetLightRadius(128.0f);
	this.SetLightColor(SColor(255, 25, 94, 157));
	this.getSprite().getConsts().accurateLighting = true;
	

	this.getSprite().SetZ(-50); //background
	this.getShape().getConsts().mapCollisions = false;

	this.Tag("has window");

	// SHOP

	this.set_Vec2f("shop offset", Vec2f(0, 0));
	this.set_Vec2f("shop menu size", Vec2f(1,1));	
	this.set_string("shop description", "Buy unholy scrolls");
	this.set_u8("shop icon", 25);
	this.SetLight(true);
	this.SetLightRadius(64.0f);
	this.SetLightColor(SColor(255, 53, 36, 65));
	this.Tag("builder always hit");
	
	{
		ShopItem@ s = addShopItem( this, "Scroll of the  ", "$jflzejfiojojfoiefjhgheoihfohflsdkhfhjkhjkgkjyfyfyjfkhjf$", "jflzejfiojojfoiefjhgheoihfohflsdkhfhjkhjkgkjyfyfyjfkhjf", "Your determination has made you reject all your humanity but you still have a chance to stop by destroying this shop.", false);
		AddRequirement( s.requirements, "blob", "blackpage", "Corrupt Crystal Shard", 1 );
	}
}

void GetButtonsFor(CBlob@ this, CBlob@ caller)
{
	this.set_bool("shop available", this.isOverlapping(caller));
}

void onCommand(CBlob@ this, u8 cmd, CBitStream @params)
{
	if (cmd == this.getCommandID("shop made item client") && isClient())
					
	{
		this.getSprite().PlaySound("/ChaChing.ogg");
	}
}
