// Priest Workshop

#include "Requirements.as";
#include "ShopCommon.as";
#include "Descriptions.as";
#include "CheckSpam.as";


void onInit( CBlob@ this )
{	 
	this.set_TileType("background tile", CMap::tile_wood_back);
	//this.getSprite().getConsts().accurateLighting = true;
	

	this.getSprite().SetZ(-50); //background
	this.getShape().getConsts().mapCollisions = false;

	// SHOP

	this.set_Vec2f("shop offset", Vec2f(0, 0));
	this.set_Vec2f("shop menu size", Vec2f(6,1));	
	this.set_string("shop description", "Buy Orbs");
	this.set_u8("shop icon", 25);

	// CLASS
	this.set_Vec2f("class offset", Vec2f(-6, 0));
	this.set_string("required class", "priest");	


	{
		ShopItem@ s = addShopItem( this, "30 Regular Orbs", "$mat_orbs$", "mat_orbs", "The basic kind of orbs.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "5 Fire Orbs", "$mat_fireorbs$", "mat_fireorbs", "Made of fire.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 30 );
	}
	{
		ShopItem@ s = addShopItem( this, "3 Bomb Orbs", "$mat_bomborbs$", "mat_bomborbs", "Far more explosive, they also destroy terrain.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 35 );
	}
	{
		ShopItem@ s = addShopItem( this, "10 Water Orbs", "$mat_waterorbs$", "mat_waterorbs", "They might stun.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 20 );
	}
	{
		ShopItem@ s = addShopItem( this, "Scroll of Town Portal", "$sreturn$", "sreturn", "Come back home safely.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 100 );
	}
	{
		ShopItem@ s = addShopItem( this, "Scroll of Reinforce", "$sreinforce$", "sreinforce", "Turns regular stone into thick stone.", true);
		AddRequirement( s.requirements, "coin", "", "Coins", 100 );
	}
	/*{
		ShopItem@ s = addShopItem( this, "Knight Corpse to Warrior", "$nwarrior$", "summonWarrior", "Turn a Knight Corpse into a Zombie Warrior.", false);
		AddRequirement( s.requirements, "blob", "knight", "Dead Knight", 1 );
	}
	
	{
		ShopItem@ s = addShopItem( this, "Archer Corpse to Arsonist", "$narsonist$", "summonSkeleton", "Turn an Archer Corpse into a Skeleton Arsonist.", false);
		AddRequirement( s.requirements, "blob", "archer", "Dead Archer", 1 );
	}	

	{
		ShopItem@ s = addShopItem( this, "Builder Corpse to Migrant", "$nmigrant$", "summonZombie", "Turn a Builder Corpse into a Zombie Migrant.", false);
		AddRequirement( s.requirements, "blob", "builder", "Dead Builder", 1 );
	}
	{
		ShopItem@ s = addShopItem( this, "Wizard Corpse to Gargoyle", "$ngarg$", "summonGargoyle", "Turn a Wizard Corpse into a Flame Gargoyle.", false);
		AddRequirement( s.requirements, "blob", "wizard", "Dead Wizard", 1 );
	}*/	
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
