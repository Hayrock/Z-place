// Scripts by Diprog, sprite by AsuMagic. If you want to copy/change it and upload to your server ask creators of this file. You can find them at KAG forum.

#include "Requirements.as"
#include "ShopCommon.as";
#include "CheckSpam.as";

void onInit( CBlob@ this )
{
	this.SetLight(true);
	this.SetLightRadius(64.0f );
	//this.getSprite().getConsts().accurateLighting = true;
	

	this.getShape().getConsts().mapCollisions = false;

	// SHOP
	this.set_Vec2f("shop offset", Vec2f(0, 0));
	this.set_Vec2f("shop menu size", Vec2f(4, 6));
	this.set_string("shop description", "Exchange materials and buy stuff");
	this.set_u8("shop icon", 25);
	


	{
		ShopItem@ s = addShopItem( this, "Blue Lantern", "$bluelantern$", "bluelantern", "A lantern with a bigger light radius but with a dim ilumination.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 10 );
	}
	{	 
		ShopItem@ s = addShopItem( this, "Wood", "$mat_wood$", "mat_wood", "Exchange 25 Gold for 250 Wood", true );
		AddRequirement( s.requirements, "blob", "mat_gold", "Gold", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Stone", "$mat_stone$", "mat_stone", "Exchange 50 Gold for 250 Stone", true );
		AddRequirement( s.requirements, "blob", "mat_gold", "Gold", 50 );
	}
	{
		ShopItem@ s = addShopItem( this, "Diving Helmet", "$divinghelmet$", "divinghelmet", "A helmet specially made for underwater exploring.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 50 );
		AddRequirement( s.requirements, "blob", "mat_gold", "Gold", 10 );
	}
	{	 
		ShopItem@ s = addShopItem( this, "Friendly Shark", "$shark$", "fshark", "It eats the apocalypse.", false, true );
		s.crate_icon = 22;
		AddRequirement( s.requirements, "coin", "", "Coins", 500 );
		AddRequirement( s.requirements, "blob", "mat_gold", "Gold", 75 );
	}
	{
		ShopItem@ s = addShopItem( this, "ball", "$ball$", "Ball", "Football, basket-ball, volley-ball,.. Everything come true with this ball.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 100 );
	}
	{
		ShopItem@ s = addShopItem( this, "Admin Sponge", "$adminsponge$", "adminsponge", "An powerfull sponge in your hands.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 100 );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 75 );
	}
	{
		ShopItem@ s = addShopItem( this, "Admin Drill", "$admindrill$", "admindrill", "An powerfull drill in your hands.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 750 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 150 );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 75 );
	}
	{
		ShopItem@ s = addShopItem( this, "Instrument", "$contrabass$", "contrabass", "Create your own kind of music.", true );
		AddRequirement( s.requirements, "coin", "", "Coins", 50 );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Class Book", "$whitebook$", "whitebook", "Buy an shit book", true );
		s.spawnNothing = true;
		AddRequirement( s.requirements, "coin", "", "Coins", 250 );
		AddRequirement( s.requirements, "blob", "whitepage", "Blue diamond", 6 );
		
	}

}

void GetButtonsFor( CBlob@ this, CBlob@ caller )
{
	u8 kek = caller.getTeamNum();	
	if (kek == 0)
	{
		this.set_bool("shop available", this.isOverlapping(caller) /*&& caller.getName() == "builder"*/ );
	}
}
								   
void onCommand( CBlob@ this, u8 cmd, CBitStream @params )
{
	
	if (cmd == this.getCommandID("shop made item"))
	{
		this.getSprite().PlaySound( "/ChaChing.ogg" );
		
		bool isServer = (getNet().isServer());
			
		u16 caller, item;
		
		if(!params.saferead_netid(caller) || !params.saferead_netid(item))
			return;
		
		CBlob@ blob = getBlobByNetworkID( caller );
		CBlob@ tree;
		Vec2f pos = this.getPosition();
		
		string name = params.read_string();
		
		{
			if(name == "whitebook") // c'est le même nom que ShopItem
			{
				if (isServer)
				{
					int r = XORRandom(6);
					string blobname;
					if(r == 0) blobname = "spyro";
					else if(r == 1) blobname = "sdragoon";
					else if(r == 2) blobname = "scrossbow";
					else if(r == 3) blobname = "swizard";
					else if(r == 4) blobname = "sassassin";
					else if(r == 5) blobname = "sburd";

					server_CreateBlob(blobname, this.getTeamNum(), this.getPosition());
				}
			}
		}
	}
}
