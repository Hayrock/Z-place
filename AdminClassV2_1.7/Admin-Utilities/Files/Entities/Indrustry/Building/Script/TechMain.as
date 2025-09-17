// Technologie Main

#include "Requirements.as"
#include "ShopCommon.as"
#include "Descriptions.as"
#include "Costs.as"
#include "CheckSpam.as"
#include "GenericButtonCommon.as"
#include "TeamIconToken.as"

const bool builder_only = false;

void onInit(CBlob@ this)
{
	this.set_TileType("background tile", CMap::tile_castle_back);
	//this.getSprite().getConsts().accurateLighting = true;

	ShopMadeItem@ onMadeItem = @onShopMadeItem;
	this.set("onShopMadeItem handle", @onMadeItem);

	this.getSprite().SetZ(-50); //background
	this.getShape().getConsts().mapCollisions = false;

	this.Tag("has window");
	this.Tag("builder always hit");

	// SHOP
	this.set_Vec2f("shop offset", Vec2f_zero);
	this.set_Vec2f("shop menu size", Vec2f(4, 3));
	this.set_string("shop description", "Construct");
	this.set_u8("shop icon", 12);
	this.Tag(SHOP_AUTOCLOSE);

	int team_num = this.getTeamNum();

	{
		ShopItem@ s = addShopItem(this, "Gun Shop", "$gunshop$", "gunshop", "A shop where you can purchase various firearms.");
		AddRequirement(s.requirements, "blob", "mat_stone", "Stone",100);
	}
	{
		ShopItem@ s = addShopItem(this, "Quarters", "$kwartier$", "kwartier", "A bunk bed for soldiers to rest in.");
		AddRequirement(s.requirements, "blob", "mat_wood", "Wood",100);
	}
	{
		ShopItem@ s = addShopItem(this, "Garage", "$garage$", "garage", "A shop where you can buy various vehicles and mounted firearms.");
		AddRequirement(s.requirements, "blob", "mat_wood", "Wood",100);
		AddRequirement(s.requirements, "blob", "mat_stone", "Stone",100);
	}
	{
		ShopItem@ s = addShopItem(this, "Factory Frame", "$factoryframe$", "factoryframe", "A Frame which allows for factories of all different types to be built within.");
		AddRequirement(s.requirements, "blob", "mat_stone", "Stone",100);
		AddRequirement(s.requirements, "blob", "mat_gold", "Gold", 50);
	}
	{
		ShopItem@ s = addShopItem(this, "Crafting Workshop", "$craftshop$", "craftshop", "A workshop that allows for making various items using materials.");
		AddRequirement(s.requirements, "blob", "mat_wood", "Wood",100);
		AddRequirement(s.requirements, "blob", "mat_steel", "Steel",50);
	}
	{
		ShopItem@ s = addShopItem(this, "Burner", "$kiln$", "kiln", "Burn wood for make coal.");
		AddRequirement(s.requirements, "blob", "mat_wood", "Wood",10);
		AddRequirement(s.requirements, "blob", "mat_stone", "Stone",150);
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
