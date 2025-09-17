// Genreic building

#include "Requirements.as"
#include "ShopCommon.as";
#include "Descriptions.as";
#include "WARCosts.as";
#include "CheckSpam.as";
#include "GenericButtonCommon.as"
#include "TeamIconToken.as"

//are builders the only ones that can finish construction?
const bool builder_only = false;

void onInit(CBlob@ this)
{
	this.set_TileType("background tile", CMap::tile_wood_back);
	//this.getSprite().getConsts().accurateLighting = true;

	ShopMadeItem@ onMadeItem = @onShopMadeItem;
	this.set("onShopMadeItem handle", @onMadeItem);

	this.getSprite().SetZ(-50); //background
	this.getShape().getConsts().mapCollisions = false;

	this.Tag("has window");


	// SHOP

	this.set_Vec2f("shop offset", Vec2f(0, 0));
	this.set_Vec2f("shop menu size", Vec2f(2,5));	
	this.set_string("shop description", "Construct");
	this.set_u8("shop icon", 12);
	
	this.Tag("builder always hit");
	
	this.Tag(SHOP_AUTOCLOSE);

	int team_num = this.getTeamNum();

	{
		ShopItem@ s = addShopItem( this, "Mini Dormitory", "$minidorm$", "minidorm", "Heal yourself or switch classes." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 10 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 10 );
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Trader Shop", "$minitradershop$", "minitradershop", "Exchange gold or buy animals." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );	
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Builder Shop", "$minibuildershop$", "minibuildershop", "Craft and buy important gadgets or switch to Builder here." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Knight Shop", "$miniknightshop$", "miniknightshop", "Buy bombs or switch to Knight here." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}	
	{
		ShopItem@ s = addShopItem( this, "Mini Archer Shop", "$miniarchershop$", "miniarchershop", "Buy arrows or switch to Archer here." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Priest's Shop", "$minipriestshop$", "minipriestshop", "Buy orbs or switch to Priest here." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}	
	{
		ShopItem@ s = addShopItem( this, "Mini Transport Tunnel", "$minitunnel$", "minitunnel", "Use them for fast travel." );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 50 );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}	
	{
		ShopItem@ s = addShopItem( this, "Mini Farm", "$minifarm$", "minifarm", "Raise animals." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Vehicle Shop", "$minivehicleshop$", "minivehicleshop", "Rip and Tear." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 50 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 25 );
	}
	{
		ShopItem@ s = addShopItem( this, "Mini Defense Shop", "$minidefenseshop$", "minidefenseshop", "Buy advanced weaponcraft." );
		AddRequirement( s.requirements, "blob", "mat_wood", "Wood", 50 );
		AddRequirement( s.requirements, "blob", "mat_stone", "Stone", 25 );
	}	
}

void GetButtonsFor(CBlob@ this, CBlob@ caller)
{
	if (!canSeeButtons(this, caller)) return;

	if (this.isOverlapping(caller))
		this.set_bool("shop available", !builder_only || caller.getName() == "builder");
	else
		this.set_bool("shop available", false);
}

void onShopMadeItem(CBitStream@ params)
{
	if (!isServer()) return;

	u16 this_id, caller_id, item_id;
	string name;

	if (!params.saferead_u16(this_id) || !params.saferead_u16(caller_id) || !params.saferead_u16(item_id) || !params.saferead_string(name))
	{
		return;
	}

	CBlob@ this = getBlobByNetworkID(this_id);
	if (this is null) return;

	CBlob@ caller = getBlobByNetworkID(caller_id);
	if (caller is null) return;

	CBlob@ item = getBlobByNetworkID(item_id);
	if (item is null) return;

	this.Tag("shop disabled"); //no double-builds
	this.Sync("shop disabled", true);

	this.server_Die();

	// open factory upgrade menu immediately
	if (item.getName() == "factory")
	{
		CBitStream factoryParams;
		factoryParams.write_netid(caller.getNetworkID());
		item.SendCommand(item.getCommandID("upgrade factory menu"), factoryParams); // NOT SANITIZED; TTH
	}
}

void onCommand(CBlob@ this, u8 cmd, CBitStream @params)
{
	if (cmd == this.getCommandID("shop made item client") && isClient())
	{
		u16 this_id, caller_id, item_id;
		string name;

		if (!params.saferead_u16(this_id) || !params.saferead_u16(caller_id) || !params.saferead_u16(item_id) || !params.saferead_string(name))
		{
			return;
		}

		CBlob@ caller = getBlobByNetworkID(caller_id);
		CBlob@ item = getBlobByNetworkID(item_id);

		if (item !is null && caller !is null)
		{
			this.getSprite().PlaySound("/Construct.ogg");
			this.getSprite().getVars().gibbed = true;
			caller.ClearMenus();
		}
	}
}
