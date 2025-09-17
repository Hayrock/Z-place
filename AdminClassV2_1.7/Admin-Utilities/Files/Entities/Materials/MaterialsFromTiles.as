#include "MakeMat.as";
#include "ParticleSparks.as";
#include "CustomBlocks.as";

void onHitMap(CBlob@ this, Vec2f worldPoint, Vec2f velocity, f32 damage, u8 customData)
{
	if (damage <= 0.0f) return;

	CMap@ map = getMap();

	if (getNet().isClient())
	{
		TileType tile = map.getTile(worldPoint).type;
		// hit bedrock
		if (map.isTileBedrock(tile))
		{
			this.getSprite().PlaySound("/metal_stone.ogg");
			sparks(worldPoint, velocity.Angle(), damage);
		}
	}

	if (getNet().isServer())
	{
		TileType tile = map.getTile(worldPoint).type;

		map.server_DestroyTile(worldPoint, damage, this);
		
		if (this.exists("hitmap_chance") ? (XORRandom(100) < (this.get_f32("hitmap_chance") * 100.00f)) : true)
		{
			f32 multiplier = this.exists("mining_multiplier") ? this.get_f32("mining_multiplier") : 1.00f;
			multiplier += Maths::Min(this.get_f32("bobonged"), 4);
			multiplier += this.get_f32("team_mining_multiplier");
		
		f32 nuite = 1 - ((worldPoint.y / 8) / map.tilemapheight);
	


		// spawn materials
		if (map.isTileStone(tile))
		{
			if (map.isTileThickStone(tile))
				MakeMat(this, worldPoint, "mat_stone", 6 * damage);
				if (nuite < 0.60f && XORRandom(100) < 30) MakeMat(this, worldPoint, "mat_iron", (2 + XORRandom(4)) * multiplier);
			else
				MakeMat(this, worldPoint, "mat_stone", 4 * damage);
				if (nuite < 0.60f && XORRandom(100) < 10) MakeMat(this, worldPoint, "mat_iron", (1 + XORRandom(3)) * multiplier);
		}
		
		else if (map.isTileGrass(tile))
				{
			MakeMat(this, worldPoint, "mat_org", 4 * damage);
		}
		
		else if (map.isTileGold(tile))
		{
			MakeMat(this, worldPoint, "mat_gold", 4 * damage);
		}

		if (map.isTileSolid(tile))
		{
			if (map.isTileCastle(tile))
			{
				MakeMat(this, worldPoint, "mat_stone", 1 * damage);
			}
			else if (map.isTileWood(tile))
			{
				MakeMat(this, worldPoint, "mat_wood", 1 * damage);
			}
		}
	}
}
}

class HarvestBlobPair
{
	string name;
	f32 amount_wood;
	f32 amount_stone;
	f32 amount_material_powder_crystal;
	HarvestBlobPair(string blobname, f32 wood, f32 stone, f32 powder_crystal)
	{
		name = blobname;
		amount_wood = wood;
		amount_stone = stone;
		amount_material_powder_crystal = powder_crystal;
	}
};

HarvestBlobPair[] pairs =
{
	HarvestBlobPair("log", 20.0f, 0.0f, 0.0f),
	HarvestBlobPair("wooden_door", 5.0f, 0.0f, 0.0f),
	HarvestBlobPair("stone_door", 0.0f, 5.0f, 0.0f),
	HarvestBlobPair("trap_block", 0.0f, 2.5f, 0.0f),
	HarvestBlobPair("whitepage", 0.0f, 7.0f, 12.0f),
};

void onHitBlob(CBlob@ this, Vec2f worldPoint, Vec2f velocity, f32 damage, CBlob@ hitBlob, u8 customData)
{
	if (!getNet().isServer() || hitBlob is null)
		return;
	// make wood from hitting certain blobs

	if (damage > 0.0f)
	{
		string name = hitBlob.getName();

		int wood = 0;
		int stone = 0;
		int powder_crystal = 0;
		for (uint i = 0; i < pairs.length; i++)
		{
			if (pairs[i].name == name)
			{
				stone = pairs[i].amount_stone * damage;
				wood = pairs[i].amount_wood * damage;
				powder_crystal = pairs[i].amount_material_powder_crystal * damage;
				break;
			}
		}

		if (wood > 0)
		{
			MakeMat(this, worldPoint, "mat_wood", wood);
		}
		if (stone > 0)
		{
			MakeMat(this, worldPoint, "mat_stone", stone);
		}
		if (powder_crystal > 0)
		{
			MakeMat(this, worldPoint, "material_powder_crystal", powder_crystal);
		}
	}
}
