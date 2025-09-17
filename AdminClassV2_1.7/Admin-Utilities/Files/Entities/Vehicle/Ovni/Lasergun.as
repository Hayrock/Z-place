#include "VehicleCommon.as"
#include "GenericButtonCommon.as"
#include "Hitters2.as"

const f32 maxDistance = 400.0f;
const int fireDelay = 6; // moins = tir plus rapide
const f32 damage = 0.5f; // dégâts par hit

const Vec2f armOffset = Vec2f(-6,0);
const Vec2f laserOffset = Vec2f(0,-8);

class MountedLaserInfo : VehicleInfo
{
	u8 timer;
	bool fire = false;
}

void onInit(CBlob@ this)
{
	Vehicle_Setup(this,
	              0.0f,
	              0.31f,
	              Vec2f(0,0),
	              false,
	              MountedLaserInfo()
	             );

	VehicleInfo@ v;
	if (!this.get("VehicleInfo", @v)) return;

	Vehicle_AddAmmo(this, v,
	                fireDelay,
	                1,
	                1,
	                "mat_stone",
	                "Laser",
	                "laser_projectile",
	                "LaserFire",
	                "EmptyFire",
	                Vec2f(-3,0)
	                );

	CSprite@ sprite = this.getSprite();
	sprite.SetZ(-10.0f);

	// Bras du laser
	CSpriteLayer@ arm = sprite.addSpriteLayer("arm", sprite.getConsts().filename, 16, 16);
	if (arm !is null)
	{
		Animation@ anim = arm.addAnimation("default",0,false);
		int[] frames = {4, 5};
		anim.AddFrames(frames);
		arm.SetOffset(armOffset);
		arm.SetRelativeZ(1.0f);
	}

	// Laser visuel
	CSpriteLayer@ laser = sprite.addSpriteLayer("laser", "LWS_Laser.png", 4,4);
	if (laser !is null)
	{
		Animation@ anim = laser.addAnimation("default",0,false);
		anim.AddFrame(0);
		laser.SetVisible(false);
		laser.setRenderStyle(RenderStyle::additive);
		laser.SetRelativeZ(-250.0f);
		laser.SetOffset(laserOffset);
	}

	this.getShape().SetRotationsAllowed(false);
	this.set_bool("facing", true);

	if (isServer())
	{
		CBlob@ ammo = server_CreateBlob("mat_laser");
		if (ammo !is null && !this.server_PutInInventory(ammo))
			ammo.server_Die();
	}
}

f32 getAimAngle(CBlob@ this, VehicleInfo@ v)
{
	AttachmentPoint@ gunner = this.getAttachments().getAttachmentPointByName("GUNNER");
	if (gunner is null || gunner.getOccupied() is null) return v.wep_angle;

	Vec2f aim_vec = gunner.getPosition() - gunner.getAimPos();
	if (this.isFacingLeft()) aim_vec.x = -aim_vec.x;

	return (-(aim_vec).getAngle() + 180.0f);
}

void onTick(CBlob@ this)
{
	VehicleInfo@ v;
	if (!this.get("VehicleInfo", @v)) return;

	MountedLaserInfo@ v_laser = cast<MountedLaserInfo@>(v);
	if (v_laser is null) return;

	AttachmentPoint@ gunner = this.getAttachments().getAttachmentPointByName("GUNNER");
	if (gunner is null || gunner.getOccupied() is null) return;

	v_laser.fire = gunner.isKeyPressed(key_action1);
	v.wep_angle = getAimAngle(this, v);

	CSprite@ sprite = this.getSprite();

	// Bras
	CSpriteLayer@ arm = sprite.getSpriteLayer("arm");
	if (arm !is null)
	{
		const f32 sign = sprite.isFacingLeft() ? -1 : 1;
		const f32 rotation = v.wep_angle * sign;
		arm.ResetTransform();
		arm.RotateBy(rotation, Vec2f(4.0f*sign,0));
		arm.animation.frame = v.getCurrentAmmo().loaded_ammo > 0 ? 1 : 0;
	}

	if (v_laser.fire)
	{
		int ticks = v_laser.timer;
		bool canFire = ticks % fireDelay == 0;

		if (v.getCurrentAmmo().loaded_ammo > 0 && canFire)
		{
			v_laser.timer = ticks + 1;
			v.getCurrentAmmo().loaded_ammo -= 1;

			Vec2f startPos = this.getPosition();
			Vec2f aimDir = gunner.getAimPos() - startPos;
			aimDir.Normalize();
			Vec2f endPos = startPos + aimDir * maxDistance;

			// Hits
			if (isServer())
			{
				HitInfo@[] blobs;
				getMap().getHitInfosFromRay(startPos, aimDir.Angle(), maxDistance, gunner.getOccupied(), blobs);

				for (int i=0; i<blobs.length; i++)
				{
					CBlob@ b = blobs[i].blob;
					if (b is null) continue;
					if ((b.hasTag("flesh") || b.hasTag("nature")) && !b.hasTag("dead"))
					{
						this.server_Hit(b, b.getPosition(), Vec2f(0,0), damage, Hitters2::energy, true);
					}
				}
			}

			// Visuel laser
			if (isClient())
			{
				CSpriteLayer@ laser = sprite.getSpriteLayer("laser");
				if (laser !is null)
				{
					Vec2f dir = endPos - startPos;
					f32 length = dir.Length();
					dir.Normalize();
					f32 angle = dir.Angle();

					laser.ResetTransform();
					laser.ScaleBy(Vec2f(length/4.0f,1.0f));
					laser.TranslateBy(Vec2f(length/2,0));
					laser.RotateBy(-angle, Vec2f());
					laser.SetVisible(true);
				}
			}
		}
	}
	else
	{
		v_laser.timer = 0;
		CSpriteLayer@ laser = sprite.getSpriteLayer("laser");
		if (laser !is null) laser.SetVisible(false);
	}

	this.set_bool("facing", this.isFacingLeft());
}

void GetButtonsFor(CBlob@ this, CBlob@ caller)
{
	if (!canSeeButtons(this, caller)) return;
	if (!Vehicle_AddFlipButton(this, caller))
		Vehicle_AddLoadAmmoButton(this, caller);
}
