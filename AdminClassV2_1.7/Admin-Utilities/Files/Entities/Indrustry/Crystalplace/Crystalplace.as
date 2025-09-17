// Crystalplace
#include "Hitters.as";

void onInit(CBlob@ this)
{
	this.SetLight(true);
	this.SetLightRadius(350.0f); //was 164.0
	this.SetLightColor(SColor(255, 26, 182, 227));

	this.Tag("builder always hit");
	this.getSprite().SetZ(-20.0f);

}