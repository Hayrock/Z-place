#include "VehicleCommon.as"
#include "Hitters1.as"
// Glider logic



void onInit(CBlob@ this )
{
	Vehicle_Setup( this,
                   105.0f, // move speed
                   0.19f,  // turn speed
                   Vec2f(0.0f, -5.0f), // jump out velocity
                   false  // inventory access
                 );
	VehicleInfo@ v;
	if (!this.get( "VehicleInfo", @v )) {
		return;
	}
	this.Tag("aerial"); //Z'place
	Vehicle_SetupAirship( this, v, -400.0f );
    
	//Vec2f pos_off(0,0);
	this.set_f32("map dmg modifier", 5.0f);
                           
    //this.getShape().SetOffset(Vec2f(-6,16));  
   // this.getShape().getConsts().bullet = true;
	//this.getShape().getConsts().transports = true;

	//add minimap icon
	this.SetMinimapVars("GUI/MiniIcons.png", 3, Vec2f(16, 16));	
	
	
if (getNet().isServer())
	{
		CBlob@ bow = server_CreateBlob( "mounted_bow" );	
		
		if (bow !is null )
		{
			bow.server_setTeamNum(this.getTeamNum());
			
			this.server_AttachTo( bow, "BOW" );
			
			this.set_u16("bowid",bow.getNetworkID());
			
		}
	}

}

void onTick( CBlob@ this )
{
	//bool isServer = getNet().isServer();
	bool isClient = getNet().isClient();
	const f32 vellen = this.getShape().vellen;
	if (this.hasAttached() || this.getTickSinceCreated() < 30) //driver, seat or gunner, or just created
	{
		VehicleInfo@ v;
		if (!this.get( "VehicleInfo", @v )) {
			return;
		}

		Vehicle_StandardControls( this, v );

		
	}
	
}

bool doesCollideWithBlob( CBlob@ this, CBlob@ blob )
{
	return Vehicle_doesCollideWithBlob_boat( this, blob );
}			 

bool canBePickedUp( CBlob@ this, CBlob@ byBlob )
{
	return false;
}

// SPRITE

void onInit( CSprite@ this )
{
}

void onTick( CSprite@ this )
{
	this.SetZ(-50.0f);
	CBlob@ blob = this.getBlob();
	this.animation.setFrameFromRatio(1.0f - (blob.getHealth()/blob.getInitialHealth()));		// OPT: in warboat too
}
void onDie(CBlob@ this)
{
	if(this.exists("bowid"))
	{
		CBlob@ bow = getBlobByNetworkID(this.get_u16("bowid"));
		if(bow !is null)
		{
			bow.server_Die();
		}
	}
}
// void onAttach(CBlob@ this, CBlob@ attached, AttachmentPoint @attachedPoint)
// {
	// VehicleInfo@ v;
	// if (!this.get("VehicleInfo", @v))
	// {
		// return;
	// }
	// Vehicle_onAttach(this, v, attached, attachedPoint);
// }