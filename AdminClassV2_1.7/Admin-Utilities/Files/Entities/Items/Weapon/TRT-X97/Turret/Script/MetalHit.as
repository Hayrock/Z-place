#include "Hitters2.as"
#include "ParticleSparks.as";

void onInit(CBlob@ this)
{
	this.Tag("metal");
}

f32 onHit(CBlob@ this, Vec2f worldPoint, Vec2f velocity, f32 damage, CBlob@ hitterBlob, u8 customData)
{
	const bool heavy = this.hasTag("heavy weight");
	f32 dmg = damage;
	
	switch (customData)
	{
		case Hitters2::builder:
			dmg *= 1.25f;
			if (hitterBlob.hasTag("neutral")) DoMetalHitFX(this);
			break;

		case Hitters2::spikes:
		case Hitters2::sword:
		case Hitters2::arrow:
		case Hitters2::stab:
			dmg *= (this.hasTag("flesh") ? 0.80f : 0.20f);
			DoMetalHitFX(this);
			break;

		case Hitters2::drill:
			dmg *= 0.50f;
			DoMetalHitFX(this);
			break;
			
		case Hitters2::bomb_arrow:
		case Hitters2::bomb:
			dmg *= 0.75f;
			break;

		case Hitters2::keg:
		case Hitters2::explosion:
			dmg *= 0.75f;
			break;

		case Hitters2::fire:
			dmg *= 0.70f;
			break;
		
		case Hitters2::burn:
			dmg *= 0.10f;
			break;
			
		case Hitters2::cata_stones:
			dmg *= 0.60f;
			break;
		case Hitters2::crush:
			dmg *= 0.80f;
			break;

		case Hitters2::flying: // boat ram
			dmg *= 1.00f;
			break;
		
		// TC		
		case Hitters2::bullet_low_cal:
			dmg *= 0.33f;
			DoMetalHitFX(this);
			break;
			
		case Hitters2::bullet_high_cal:
			dmg *= 1.00f;
			DoMetalHitFX(this);
			break;
			
		case Hitters2::shotgun:
			dmg *= 0.10f;
			DoMetalHitFX(this);
			break;
			
		case Hitters2::radiation:
			dmg *= (this.hasTag("flesh") ? 0.50f : 0.00f);
			break;
			
		case Hitters2::electric:
			dmg *= (this.hasTag("flesh") ? 3.00f : 0.00f);
			break;
	}
	
	return dmg;
}

void DoMetalHitFX(CBlob@ this)
{
	this.getSprite().PlaySound("dig_stone.ogg", 1.0f, 0.8f + (XORRandom(100) / 1000.0f));
	// sparks(this.getPosition(), 1, 1);
}