// Generic building

#include "Requirements.as"
#include "ShopCommon.as";
#include "Descriptions.as";
#include "WARCosts.as";
#include "CheckSpam.as";

//are builders the only ones that can finish construction?
const bool builder_only = false;

void onInit( CBlob@ this )
{	 
	this.set_TileType("background tile", CMap::tile_castle_back_moss);
	//this.getSprite().getConsts().accurateLighting = true;

	this.getSprite().SetZ(-50); //background
	this.getShape().getConsts().mapCollisions = false;

	// SHOP

	this.set_Vec2f("shop offset", Vec2f(0, 0));
	this.set_Vec2f("shop menu size", Vec2f(8,3));	
	this.set_string("shop description", "Construct");
	this.set_u8("shop icon", 12);
	
	this.Tag("builder always hit");
	
	this.Tag(SHOP_AUTOCLOSE);
	
	
	{
		ShopItem@ s = addShopItem( this, "Undead Trader", "$undeadtradershop$", "undeadtradershop", "Buy things." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 50 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 150 );
	}
	{
		ShopItem@ s = addShopItem( this, "Undead Tunnel", "$undeadtunnel$", "undeadtunnel", "Travel fast." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 100 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 300 );
	}
	{
		ShopItem@ s = addShopItem( this, "Undead Barracks", "$undeadbarracks$", "undeadbarracks", "Switch classes." );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 100 );
	}
	{
		ShopItem@ s = addShopItem( this, "Prohibited Scroll Shop", "$ProhibitedScrollsShop$", "ProhibitedScrollsShop", "Buy all demonics scrolls." );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 250 );
		AddRequirement( s.requirements, "blob", "blackpage", "Corrupted Crystal Shards", 1 );		
	}
	{
		ShopItem@ s = addShopItem( this, "Zombie Portal", "$reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhg$", "reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhg", "Summoned the monsters underground to terrorize the players" );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 500 );
		AddRequirement( s.requirements, "blob", "blackpage", "Corrupted Crystal Shards", 2 );
	}
	{
		ShopItem@ s = addShopItem( this, "Blood Portal", "$reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhgjlkjklj$", "reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhgjlkjklj", "Summoned the monsters underground to terrorize the players" );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 1000 );
		AddRequirement( s.requirements, "blob", "blackpage", "Corrupted Crystal Shards", 5 );
	}
	{
		ShopItem@ s = addShopItem( this, "Statue of greatest", "$dksjgheiruvhirbneuirg$", "dksjgheiruvhirbneuirg", "Show your greatness with this towering statue." );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 250 );
		AddRequirement( s.requirements, "blob", "blackpage", "Corrupted Crystal Shards", 1 );
	}
}

void GetButtonsFor( CBlob@ this, CBlob@ caller )
{
	if(this.isOverlapping(caller))
		this.set_bool("shop available", !builder_only || caller.getName() == "undeadbuilder" );
	else
		this.set_bool("shop available", false );
}
								   
void onCommand( CBlob@ this, u8 cmd, CBitStream @params )
{
	bool isServer = getNet().isServer();
	if (cmd == this.getCommandID("shop made item"))
	{
		this.Tag("shop disabled"); //no double-builds
		
		CBlob@ caller = getBlobByNetworkID( params.read_netid() );
		CBlob@ item = getBlobByNetworkID( params.read_netid() );
		if (item !is null && caller !is null)
		{
			this.getSprite().PlaySound("/Construct.ogg" ); 
			this.getSprite().getVars().gibbed = true;
			this.server_Die();

			// open factory upgrade menu immediately
			if (item.getName() == "factory")
			{
				CBitStream factoryParams;
				factoryParams.write_netid( caller.getNetworkID() );
				item.SendCommand( item.getCommandID("upgrade factory menu"), factoryParams );
			}
		}
	}
}
