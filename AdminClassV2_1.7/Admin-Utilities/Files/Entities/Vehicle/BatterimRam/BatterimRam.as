#include "VehicleCommon.as";
#include "Hitters2.as";

// BatterimRam logic 

void onInit( CBlob@ this )
{		
	Vehicle_Setup( this,
				   750.0f, // move speed default is 30.0
				   10.31f,  // turn speed default is 0.31
				   Vec2f(0.0f, 0.0f), // jump out velocity
				   false  // inventory access
				   );
	VehicleInfo@ v;
	if (!this.get("VehicleInfo", @v))
	{
		return;
	}

	Vehicle_SetupGroundSound( this, v, "WoodenWheelsRolling", // movement sound
							  1.0f, // movement sound volume modifier   0.0f = no manipulation
							  1.0f // movement sound pitch modifier     0.0f = no manipulation
							);
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 1, Vec2f(-22.0f,4.0f) );
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 0, Vec2f(-15.0f,10.0f) );
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 0, Vec2f(-5.0f,10.0f) );
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 0, Vec2f(5.0f,10.0f) );
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 0, Vec2f(15.0f,10.0f) );
	Vehicle_addWheel( this, v, "StoneWheels.png", 16, 16, 1, Vec2f(22.0f,4.0f) );
	
	this.getSprite().SetZ(-50.0f);
	this.getShape().SetOffset(Vec2f(0,6));
	this.set_f32("velocity", 0.0f); //Z'place KM
	Vec2f massCenter(0, 8);
	this.getShape().SetCenterOfMassOffset(massCenter);
	this.set_Vec2f("mass center", massCenter);
	
	// converting
	this.Tag("convert on sit");

	this.set_f32("map dmg modifier", 0.001f); //2.0

	{
		Vec2f[] shape = { Vec2f(  2,  8 ),
						  Vec2f(  4, -6 ),
						  Vec2f( 22, -6 ),
						  Vec2f( 26,  8 ) };
		this.getShape().AddShape( shape );
	}

	this.addCommandID("attach vehicle");
}

void onTick( CBlob@ this )
{	
	  f32 velocity = this.get_f32("velocity"); //Z'PLACE KM
	const int time = this.getTickSinceCreated();
	if (this.hasAttached() || time < 30) //driver, seat or gunner, or just created
	{
		VehicleInfo@ v;
		if (!this.get( "VehicleInfo", @v )) {
			return;
		}

		// load new item if present in inventory
		Vehicle_StandardControls( this, v );
	}
	else if(time % 30 == 0)
	{
		VehicleInfo@ v;
		if (!this.get( "VehicleInfo", @v )) {
			return;
		}
		Vehicle_StandardControls( this, v ); //just make sure it's updated
	}
}

// void GetButtonsFor( CBlob@ this, CBlob@ caller )
// {
	// /*if(!Vehicle_AddFlipButton( this, caller))
		// Vehicle_AddAttachButton( this, caller);*/
// }

bool Vehicle_canFire( CBlob@ this, VehicleInfo@ v, bool isActionPressed, bool wasActionPressed, u8 &out chargeValue )
{
	return false;
}

void Vehicle_onFire( CBlob@ this, VehicleInfo@ v, CBlob@ bullet, const u8 _charge ) {}

void onCommand( CBlob@ this, u8 cmd, CBitStream @params )
{
	if (cmd == this.getCommandID("attach vehicle"))
	{
		CBlob@ vehicle = getBlobByNetworkID( params.read_netid() );
		if (vehicle !is null)
		{
			vehicle.server_AttachTo( this, "VEHICLE" );
		}
	}
}

bool doesCollideWithBlob( CBlob@ this, CBlob@ blob )
{
	return Vehicle_doesCollideWithBlob_boat( this, blob );
}

void onHealthChange( CBlob@ this, f32 oldHealth )
{
	const f32 threshold = this.getInitialHealth() * 0.25f;
	
	if (this.getHealth() < threshold && oldHealth >= threshold)
	{	
		CSpriteLayer@ wheel = this.getSprite().getSpriteLayer("!w 2");
		if (wheel !is null)
			wheel.SetVisible( false );

		makeGibParticle( "StoneWheels.png", 
			this.getPosition()+wheel.getOffset(), this.getVelocity() + getRandomVelocity( 90, 5, 80 ), 
			0, 0, Vec2f (16,16), 2.0f, 20, "/material_drop", 0 );

	}
}

void onCollision( CBlob@ this, CBlob@ blob, bool solid )
{
	if (blob !is null) {
		TryToAttachVehicle( this, blob );
	}
}
void onRender(CSprite@ this)
{
	if (this is null) return;

	AttachmentPoint@ pilot = this.getBlob().getAttachments().getAttachmentPointByName("DRIVER");
	if (pilot !is null	&& pilot.getOccupied() !is null && pilot.getOccupied().isMyPlayer())
	{
		drawFuelCount(this.getBlob());
	}
}

void drawFuelCount(CBlob@ this)
{
    f32 velocity = this.get_f32("velocity");

    // Vitesse réelle (moteur physique)
    f32 realSpeed = this.getVelocity().getLength() * 6.90f;

    // Position fixe en bas à gauche
    Vec2f screen = getDriver().getScreenDimensions();
    Vec2f basePos = Vec2f(25, screen.y - 100); // marge en bas

    // Dimensions du fond
    Vec2f boxUpperLeft = basePos - Vec2f(10, 10);
    Vec2f boxLowerRight = basePos + Vec2f(200, 80);

    // Fond semi-transparent (noir 150/255)
    GUI::DrawPane(boxUpperLeft, boxLowerRight, SColor(150, 0, 0, 0));

    // Texte en plus grand
    GUI::SetFont("menu"); // "menu" est lisible, tu peux tester "hud" aussi
    GUI::DrawText("⚡ Speed : "  + int(realSpeed) + " km/h", basePos + Vec2f(0, 20), color_white);
}
