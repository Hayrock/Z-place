// MakeCrate.as
// Crée une caisse qui devient un blob quand on la déplie
// inventoryName sert pour l'affichage dans l'inventaire

// --- Initialisation de la blacklist ---
shared CBlob@ server_MakeCrate(string blobName, string inventoryName, int frameIndex, int team, Vec2f pos, bool init = true)
{
	CBlob@ crate = server_CreateBlobNoInit("crate");

	if (crate !is null)
	{

    string[] blacklist = {
        // --- Exploits / Grief ---
        "necromancer", "shorde", "waterelemental", "fireelemental",
        "earthelemental", "airelemental", "fireblob", "raven",
        "greg", "abomination", "bison", "shark",

        // --- Weapons ---
        "ak47", "bergman", "bigiron", "jeremy", "jeremymk2",
        "leveraction", "martyrifle", "lewisgun", "m1", "m95",
        "mp18", "mp40", "sasha", "shitgun", "sigfried", "smalliron",
        "stergun", "stergunmk2", "stg44", "supershogun", "thundertube",
        "trenchgun", "sergey", "shitshot", "rocketlauncher", "rpg",
        "dynamite", "fraggrenade", "tnt", "antitank",
        "mat_dynamite", "mat_fraggrenade", "mat_tnt", "mat_antitank",

        // --- Buildings / Factories ---
        "techshop", "factoryjeffery", "factorym95", "factorymp18",
        "garage", "gunshop", "gunzerkershop", "kiln", "kwartier",
        "factorybeer", "factoryframe", "factoryjeremy", "factoryshitcar",
        "factorysteel", "factorystergun", "factoryadvancedbergman",
        "factoryadvanceddynamite", "factoryadvancedframe", "polymerfactory",
        "necromancershop", "undeadbuilding", "undeadbarracks",
        "craftshop", "techmain", "blackbuilding",

        // --- Materials ---
        "mat_steel", "mat_smallrocket", "mat_coal", "mat_tape", "mat_bolts",
        "mat_cementing", "mat_polymer", "mat_elec", "material_powder_crystal",
        "mat_iron", "mat_bedrock", "mat_org", "mat_sawrocket", "mat_sammissile",
        "mat_gatlingammo", "mat_battery",

        // --- Vehicles / Misc ---
        "snoop", "pantsershot", "cal050", "sam", "sat", "sentry",
        "lws", "lws_missile", "lws_aircraft", "ultrashotgun", "shitcar",
        "pantserwagen", "zapper", "chickencannonshell", "cannonball", "rocket",

        // --- Bosses / Monsters ---
        "BossGreenTroll", "BossMinotaurKing", "minotaur", "BossRabidDog",
        "BossRedDragon", "tmbossmessage", "minibossmessage", "wbossmessage",
        "dbossmessage", "ddbossmessage", "rdbossmessage", "fbossmessage",
        "zbison", "zbison2", "zchicken", "zombie", "zombie2", "zombiearm",
        "zombieknight", "zombieknight2", "immolator", "flamebag",
        "skeleton", "skeleton2", "wraith", "wraith2", "phellknight",

        // --- Fun / Meme / Spam items ---
        "babby", "beer", "bobomax", "bobongo", "boof", "crak", "domino",
        "fiks", "foof", "fusk", "gooby", "love", "paxilon", "propesko",
        "radpill", "rippio", "schisk", "stim", "vodka", "pootgas",
        "fumes", "sosek", "sosekflame", "piglet", "bunny", "birb",
        "youwillneverfindme", "musicbox", "scrollundead", "hayrock",
        "catto", "catto2", "digger", "gasbag", "gasbag2",
        "greg2", "horror", "pankou", "pankou2", "pbanshee", "pbrute",
        "pcrawler", "pcrawler2", "pgreg", "greg0", "sfshark", "sshark",
        "oct", "smeteor", "meteor",

        // --- Pages / Misc ---
        "blackpage", "whitepage", "Stop_search_file_you_are_ridiculous",
        "priest_orb", "wizard_orb", "tea", "nukeexplossion",
        "jflzejfiojojfoiefjhgheoihfohflsdkhfhjkhjkgkjyfyfyjfkhjf",
        "fzejklfjzofzjhfeznlbgkecnegnlhkggcvhlihfcilerghneilhn",
        "reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhgjlkjklj",
        "reiughdfkjhgreuihgjkjjhgkjldfhgurvnjfdkdhglkdhufhgrklhgdkljrhgukhfkjhg",
        "dksjgheiruvhirbneuirg", "Bekkit", "Vinyl", "sarsonist", "spyro"
    };

    for (uint i = 0; i < blacklist.length; i++)
	{
		if(blobName == blacklist[i])
		{
            client_AddToChat("ALERT: Attempted to spawn blacklisted item: " + blobName, SColor(255, 255, 0, 0));
            return null;
		}
	}
	    CBlob@ crate = server_CreateBlobNoInit("crate");
    if (crate is null) return null;

		crate.server_setTeamNum(team);
		crate.setPosition(pos);
		crate.set_string("packed", blobName);
		crate.set_string("packed name", inventoryName);
		crate.set_u8("frame", frameIndex);
		if (init)
			crate.Init();
	}

	return crate;
}

shared CBlob@ server_MakeCrateOnParachute(string blobName, string inventoryName, int frameIndex, int team, Vec2f pos)
{
	CBlob@ crate = server_MakeCrate(blobName, inventoryName, frameIndex, team, pos, false);

	if (crate !is null)
	{
		crate.Tag("parachute");
		//if (blobName == "catapult" || blobName == "ballista") {
		//  crate.Tag("unpack on land");
		//}
		crate.Init();
	}

	return crate;
}

shared Vec2f getDropPosition(Vec2f drop)
{
	drop.x += -16.0f + 32.0f * 0.01f * XORRandom(100);
	drop.y = 32.0f + 8.0f * 0.01f * XORRandom(100);; // sky
	return drop;
}

shared void PackIntoCrate(CBlob@ this, int frameIndex)
{
	server_MakeCrate(this.getName(), this.getInventoryName(), frameIndex, this.getTeamNum(), this.getPosition());
	this.server_Die();
}
