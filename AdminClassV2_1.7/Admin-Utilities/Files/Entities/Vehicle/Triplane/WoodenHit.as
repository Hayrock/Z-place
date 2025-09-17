#include "Hitters2.as"

void onInit(CBlob@ this)
{
	this.Tag("wood");
}

f32 onHit(CBlob@ this, Vec2f worldPoint, Vec2f velocity, f32 damage, CBlob@ hitterBlob, u8 customData)
{
	const bool heavy = this.hasTag("heavy weight");
	f32 dmg = damage;
	
	switch (customData)
	{
		case Hitters2::builder:
			dmg *= 2.00f;
			break;

		case Hitters2::spikes:
		case Hitters2::sword:
		case Hitters2::arrow:
		case Hitters2::stab:
			dmg *= 0.75f;
			break;

		case Hitters2::drill:
			dmg *= 0.85f;
			break;
			
		case Hitters2::bomb_arrow:
		case Hitters2::bomb:
			dmg *= 2.50f;
			break;

		case Hitters2::keg:
		case Hitters2::explosion:
			dmg *= 3.00f;
			break;

		case Hitters2::fire:
			dmg *= 10.00f;
			break;
		
		case Hitters2::burn:
			dmg *= 8.00f;
			break;
			
		case Hitters2::cata_stones:
			dmg *= 6.00f;
			break;
		case Hitters2::crush:
			dmg *= 4.00f;
			break;

		case Hitters2::flying: // boat ram
			dmg *= 6.00f;
			break;
		
		// TC		
		case Hitters2::bullet_low_cal:
			dmg *= 0.75f;
			break;
			
		case Hitters2::bullet_high_cal:
			dmg *= 1.00f;
			break;
			
		case Hitters2::shotgun:
			dmg *= 0.75f;
			break;
			
		case Hitters2::radiation:
			dmg *= 0.05f;
			break;
	}

	return dmg;
}