#include "Requirements.as";
#include "ShopCommon.as";
#include "CheckSpam.as";						
#include "Costs.as";

void onInit(CBlob@ this)
{
    this.SetLight(true);
    this.getShape().getConsts().mapCollisions = false;
    this.addCommandID("shop made item");
    
    // SHOP
    this.set_Vec2f("shop offset", Vec2f(0,0));
    this.set_Vec2f("shop menu size", Vec2f(3,2));
    this.set_string("shop description", "Burn to make material.");
    this.set_u8("shop icon", 25);
    
    // === SHOP ITEMS ===
    {
        ShopItem@ s = addShopItem(this, "Coal (5)", "$mat_coal$", "mat_coal-5", "Burn wood to get coal.", true);
        AddRequirement(s.requirements, "blob", "mat_wood", "Wood", 10);
        s.spawnNothing = true;
    }
    {
        ShopItem@ s = addShopItem(this, "Steel (2)", "$mat_steel$", "mat_steel-2", "Refine iron to get steel using coal.", true);
        AddRequirement(s.requirements, "blob", "mat_iron", "Iron Ore", 5);
        AddRequirement(s.requirements, "blob", "mat_coal", "Coal", 5);
        s.spawnNothing = true;
    }
    {
        ShopItem@ s = addShopItem(this, "Cementing Paste (3)", "$mat_cementing$", "mat_cementing-3", "Make Cementing Paste using stone and coal.", true);
        AddRequirement(s.requirements, "blob", "mat_stone", "Stone", 5);
        AddRequirement(s.requirements, "blob", "mat_coal", "Coal", 10);
        s.spawnNothing = true;
    }
    {
        ShopItem@ s = addShopItem(this, "Polymer (4)", "$mat_polymer$", "mat_polymer-4", "Create Polymer from crystal powder, organic waste, and coal.", true);
        AddRequirement(s.requirements, "blob", "material_powder_crystal", "Crystal Powder", 5);
        AddRequirement(s.requirements, "blob", "mat_org", "Organic Waste", 10);
        AddRequirement(s.requirements, "blob", "mat_coal", "Coal", 10);
        s.spawnNothing = true;
    }
    {
        ShopItem@ s = addShopItem(this, "Bedrock Powder (6)", "$mat_bedrock$", "mat_bedrock-6", "Get Bedrock Powder.", true);
        AddRequirement(s.requirements, "blob", "material_powder_crystal", "Crystal Powder", 10);
        AddRequirement(s.requirements, "blob", "mat_org", "Organic Waste", 30);
        AddRequirement(s.requirements, "blob", "mat_iron", "Iron Ore", 25);
        AddRequirement(s.requirements, "blob", "mat_coal", "Coal", 50);
        s.spawnNothing = true;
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
        this.getSprite().PlaySound("/KnifeStab.ogg");
    }
    
    if (!isServer()) return;
    
    u16 callerID, itemID;
    if (!params.saferead_netid(callerID) || !params.saferead_netid(itemID)) return;
    
    string name = params.read_string();
    
    if (name.findFirst("mat_") != -1)
    {
        CBlob@ callerBlob = getBlobByNetworkID(callerID);
        if (callerBlob is null) return;
        
        string[] tokens = name.split("-");
        if (tokens.length != 2) return;
        
        string matName = tokens[0];
        int quantity = parseInt(tokens[1]);
        
        // Créer les matériaux
        for (int i = 0; i < quantity; i++)
        {
            CBlob@ newMat = server_CreateBlobNoInit(matName);
            if (newMat !is null)
            {
                newMat.setPosition(callerBlob.getPosition() + Vec2f((i % 5) * 8 - 16, -10 - (i / 5) * 8));
                newMat.server_setTeamNum(callerBlob.getTeamNum());
                newMat.Init();
                
                // Essayer de mettre dans l'inventaire, sinon drop au sol
                if (!callerBlob.server_PutInInventory(newMat))
                {
                    // Drop organisé au sol pour éviter l'encombrement
                    Vec2f dropPos = callerBlob.getPosition() + Vec2f((i % 5) * 12 - 24, -15 - (i / 5) * 8);
                    newMat.setPosition(dropPos);
                }
            }
        }
    }
}