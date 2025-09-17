#include "Hitters2.as";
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
		{

			string name = hitterBlob.getName();

			// Seuls haygod et scout peuvent infliger des dégâts
			if (name == "haygod" || name == "scout")
			{
				if (hitterBlob.hasTag("primary"))
					DoMetalHitFX(this);

				dmg *= 1.0f; // dégâts normaux
				this.getSprite().PlayRandomSound("/MetalHitSound");
			}
			else
			{
				dmg = 0.0f; // toutes les autres classes = aucun dégât
			}
		}
			break;

			case Hitters2::sword:
			case Hitters2::arrow:
			case Hitters2::stab:
				dmg = 0.0f;
				break;

			case Hitters2::bomb:
				dmg *= 0.05f;
				break;

			case Hitters2::keg:
			case Hitters2::explosion:
				dmg *= 0.01f;
				break;

			case Hitters2::bomb_arrow:
				dmg *= 0.01f;
				break;

			case Hitters2::cata_stones:
				dmg *= 0.0f;
				break;
				
			case Hitters2::crush:
				dmg *= 4.0f;
				break;

			case Hitters2::flying: // boat ram
				dmg *= 0.2f;
				break;
				
				// ZOMBIE 			
				case Hitters2::bite:
				dmg *= 0.1f;
				break;
					
				case Hitters2::zombie: 
				dmg *= 0.1f;
				break;
					
				case Hitters2::skeleton: 
				dmg *= 0.1f;
				break;
					
				// GUN
				case Hitters2::bullet: // boat ram
				dmg *= 0.1f;
				break;
			}

			return dmg;
}

void DoMetalHitFX(CBlob@ this)
{
	this.getSprite().PlaySound("dig_stone.ogg", 1.0f, 0.8f + (XORRandom(100) / 1000.0f));
	// sparks(this.getPosition(), 1, 1);
}