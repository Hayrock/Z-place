// Darklace
#include "Hitters.as";

void onInit(CBlob@ this)
{
	this.SetLight(true);
	this.SetLightRadius(150.0f); //was 164.0
	this.SetLightColor(SColor(255, 92, 0, 185));

	this.Tag("builder always hit");								
	this.getSprite().SetZ(-20.0f);
}