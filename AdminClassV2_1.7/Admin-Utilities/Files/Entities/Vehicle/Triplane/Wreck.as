#include "Hitters.as";
#include "Requirements.as";
#include "Requirements_Tech.as";
#include "ShopCommon.as";


void SetupShopCommands(CBlob@ this)
{
    this.addCommandID("shop made item");
    this.addCommandID("shop made item client");
    printf("Shop commands registered");
}

void onInit(CBlob@ this)
{
    printf("Wreck onInit start");
	SetupShopCommands(this);

    this.getSprite().SetZ(-50); // arrière-plan
    this.Tag("has window");

    // SHOP
    this.set_Vec2f("shop offset", Vec2f(0, 0));
    this.set_Vec2f("shop menu size", Vec2f(2,2));
    this.set_string("shop description", this.getInventoryName());
    this.set_u8("shop icon", 15);

    AddIconToken("$icon_repair$", "InteractionIcons.png", Vec2f(32, 32), 15);

    string configName = this.getName();
    printf("Config name: " + configName);

    // --- Ajouter les items du shop ---
    ShopItem@ s = null;

    if (configName == "caravelwreck")
    {
        @s = addShopItem(this, "Repair", "$icon_repair$", "Caravel", "Repair this badly damaged vehicle.", false, false);
        AddRequirement(s.requirements, "blob", "mat_wood", "Wood", 750);
        AddRequirement(s.requirements, "coin", "", "Coins", 1000);
        s.spawnNothing = false;
        printf("Added Caravel Repair item");
    }
    else if (configName == "triplanewreck")
    {
        @s = addShopItem(this, "Repair", "$icon_repair$", "triplane", "Repair this badly damaged vehicle.", false, false);
        AddRequirement(s.requirements, "blob", "mat_wood", "Wood", 150);
        AddRequirement(s.requirements, "coin", "", "Coins", 100);
		s.spawnNothing = false;
        printf("Added Triplane Repair item");
    }

    if (s !is null)
    {
        s.customButton = true;
        s.buttonwidth = 2;
        s.buttonheight = 2;
        printf("Custom button configured for: " + s.name);
    }
    else
    {
        printf("No ShopItem was created!");
    }

    printf("Wreck onInit end");
}

void GetButtonsFor(CBlob@ this, CBlob@ caller)
{
    this.set_bool("shop available", this.isOverlapping(caller));
    printf("GetButtonsFor called, overlapping: " + this.isOverlapping(caller));
}

void onCommand(CBlob@ this, u8 cmd, CBitStream @params)
{
    if (cmd == this.getCommandID("shop made item client") && isClient())
    {
        printf("Playing client sound");
        this.getSprite().PlaySound("/ConstructShort.ogg");
		this.server_Die();
    }

    if (cmd == this.getCommandID("shop made item") && isServer())
    {
        string name = params.read_string();
        CBlob@ callerBlob = getBlobByNetworkID(params.read_netid());
        if (callerBlob is null) return;

        printf("Repair command received, creating: " + name);

        // Crée le véhicule réparé à la place du Wreck
        CBlob@ blob = server_CreateBlob(name, callerBlob.getTeamNum(), this.getPosition());
        if (blob !is null)
        {
            printf("Created new " + name);
        }
    }
}

f32 onHit(CBlob@ this, Vec2f worldPoint, Vec2f velocity, f32 damage, CBlob@ hitterBlob, u8 customData)
{
	if (this.getTickSinceCreated() < 60) return 0;
	
	switch (customData)
	{
		case Hitters::fall:
		case Hitters::fire:
		case Hitters::burn:
			return damage * 0.10f;
	}
	
	return damage;
}

void onTick(CBlob@ this)
{
	if(!isClient()){return;}
	u32 tick = this.getTickSinceCreated();
	if (tick < 900 && getGameTime() % 10 == 0)
	{
		ParticleAnimated("LargeSmoke", this.getPosition() + Vec2f(XORRandom(32) - 16, XORRandom(16) - 8), Vec2f(0.5f, -0.75f), 0, 1.00f + (XORRandom(10) * 0.1f), 10 + XORRandom(10), 0, false);
	}
}
