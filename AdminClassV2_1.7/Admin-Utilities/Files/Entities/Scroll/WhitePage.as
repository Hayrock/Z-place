//#include "Hitters.as"

void onInit(CSprite@ this)
{
	this.animation.frame = XORRandom(4);

	this.getCurrentScript().runFlags |= Script::remove_after_this;
}

void onInit( CBlob@ this )
{
	this.SetLight(true);
	this.SetLightRadius(64.0f);
	this.SetLightColor(SColor(255, 25, 94, 157));
	//block knight sword
	this.Tag("ignore sword");
	this.Tag("ignore fall");
	
	if (getNet().isServer())
	{
		this.server_SetTimeToDie(240 + XORRandom(60));

		this.server_setTeamNum(-1);

		dictionary harvest;
		harvest.set('material_powder_crystal', 20);
		this.set('harvest', harvest);
	}

}