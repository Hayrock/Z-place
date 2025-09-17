// Simple chat processing example.
// If the player sends a command, the server does what the command says.
// You can also modify the chat message before it is sent to clients by modifying text_out
// By the way, in case you couldn't tell, "mat" stands for "material(s)"

#include "MakeSeed.as";
#include "MakeCrate.as";
#include "MakeScroll.as";
#include "StandardControls.as";

const bool ChatCommandCoolDown = true; // enable if you want cooldown on your server
const uint ChatCommandDelay = 3 * 30; // Cooldown in seconds

void onInit(CRules@ this)
{
	this.addCommandID("SendChatMessage");
}

bool onServerProcessChat(CRules@ this, const string& in text_in, string& out text_out, CPlayer@ player)
{
	//--------MAKING CUSTOM COMMANDS-------//
	// Making commands is easy - Here's a template:
	//
	// if (text_in == "!YourCommand")
	// {
	//	// what the command actually does here
	// }
	//
	// Switch out the "!YourCommand" with
	// your command's name (i.e., !cool)
	//
	// Then decide what you want to have
	// the command do
	//
	// Here are a few bits of code you can put in there
	// to make your command do something:
	//
	// blob.server_Hit(blob, blob.getPosition(), Vec2f(0, 0), 10.0f, 0);
	// Deals 10 damage to the player that used that command (20 hearts)
	//
	// CBlob@ b = server_CreateBlob('mat_wood', -1, pos);
	// insert your blob/the thing you want to spawn at 'mat_wood'
	//
	// player.server_setCoins(player.getCoins() + 100);
	// Adds 100 coins to the player's coins
	//-----------------END-----------------//

	// cannot do commands while dead

	if (player is null)
		return true;

	CBlob@ blob = player.getBlob(); // now, when the code references "blob," it means the player who called the command

	if (blob is null || text_in.substr(0, 1) != "!") // dont continue if its not a command
	{
		return true;
	}

	const Vec2f pos = blob.getPosition(); // grab player position (x, y)
	const int team = blob.getTeamNum(); // grab player team number (for i.e. making all flags you spawn be your team's flags)
	const bool isMod = player.isMod();
	const string gamemode = this.gamemode_name;
	bool wasCommandSuccessful = true; // assume command is successful 
	string errorMessage = ""; // so errors can be printed out of wasCommandSuccessful is false
	SColor errorColor = SColor(255,255,0,0); // ^

	if (!isMod && gamemode == "Sandbox" || ChatCommandCoolDown) // chat command cooldown timer
	{
		uint lastChatTime = 0;
		uint gameTime = getGameTime();
		if (blob.exists("chat_last_sent"))
		{
			lastChatTime = blob.get_u16("chat_last_sent");
			if (gameTime < lastChatTime)
			{
				return true;
			}
		}
	}

	
	// commands that don't rely on sv_test being on (sv_test = 1)

	if (isMod)
	{
		if (text_in == "!bot")
		{
			AddBot("Henry");
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;			
		}

		else if (text_in == "!spawnwater")
		{
			getMap().server_setFloodWaterWorldspace(pos, true);
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		else if (text_in == "!removewater")
		{
			 CMap@ map = getMap();
    if (map is null) return false;

    Vec2f mapSize = map.getMapDimensions(); // taille en pixels
    int tilesX = mapSize.x / map.tilesize;
    int tilesY = mapSize.y / map.tilesize;

    for (int x = 0; x < tilesX; ++x)
    {
        for (int y = 0; y < tilesY; ++y)
        {
            Vec2f tpos(x * map.tilesize + map.tilesize/2, y * map.tilesize + map.tilesize/2);
            if (map.isInWater(tpos))
            {
                map.server_setFloodWaterWorldspace(tpos, false);
            }
        }
    }

    warn("ADMIN COMMAND :" + player.getUsername() + " used !removewater to remove all water.");
    return false;
}
		else if (text_in == "!debug")
		{
			CBlob@[] all;
			getBlobs(@all);

			for (u32 i = 0; i < all.length; i++)
			{
				CBlob@ blob = all[i];
				print("[" + blob.getName() + " " + blob.getNetworkID() + "] ");
			}
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		else if (text_in == "!endgame")
		{
			this.SetCurrentState(GAME_OVER); //go to map vote
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		else if (text_in == "!startgame")
		{
			this.SetCurrentState(GAME);
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		else if (text_in == "!admin") // spawn Haygod
		{
			CBlob@ a = player.getBlob();  
			if (a !is null)
			{
				CBlob@ newBlob = server_CreateBlob("Haygod", a.getTeamNum(), a.getPosition());
				if (newBlob !is null)
				{
					newBlob.server_SetPlayer(a.getPlayer()); 
					a.server_SetPlayer(null); 
					a.server_Die();
				}
			}
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		else if (text_in == "!invincible")
		{
			if (player !is null)
			{
				CBlob@ blob = player.getBlob();
				if (blob !is null)
				{
					if (blob.hasTag("invincible"))
					{
						blob.RemoveScript('Saw.as');
						blob.RemoveScript('Lantern.as');
						blob.RemoveScript('IgnoreDamage.as');
						blob.RemoveScript('Gramophone.as');
						blob.Untag("invincible");
						client_AddToChat("You're not invincible!");
					}
					else
					{
						blob.AddScript('Saw.as');
						blob.AddScript('Lantern.as');
						blob.AddScript('IgnoreDamage.as');
						blob.server_SetHealth(1000);
						blob.AddScript('Gramophone.as');
						blob.Tag("invincible");
						if (isServer())
							client_AddToChat("You're now invincible!");
					}
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;	
				}
			}
		}
		else if (text_in.substr(0, 5) == ("!hold"))
		{
			CBlob@ a = player.getBlob();
			if (a is null) return true;
			string target = text_in.substr(6);
			CPlayer@ targetPlayer = getPlayerByUsername(target);
			if (targetPlayer is null) 
			{
				client_AddToChat("Player not found: " + target);
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;	
			}
			CBlob@ targetBlob = targetPlayer.getBlob();
			if (targetBlob is null) 
			{
				client_AddToChat("Target has no blob: " + target);
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;	
			}
			a.server_AttachTo(targetBlob, 0); // 0 = point d’attache par défaut
			client_AddToChat(player.getUsername() + " is now holding " + target);
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
		}
		
		else if (text_in.substr(0, 7) == ("!remove"))
		{
			string target = text_in.substr(8);
			CBlob@[] blobs; getBlobsByName(target, @blobs); 
			int removed = 0;
			for(int i = 0; i < blobs.length(); i++)
			{ 
				if (blobs[i] !is null)
				{
					blobs[i].server_Die(); 
					removed++;
				}
			}
			client_AddToChat("Removed " + removed + " blobs of type: " + target, SColor(255, 200, 0, 0));
			warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;
		}
		else if (text_in == "!c" && player.getUsername() == "wanted6") //Utiliser seulement en dernier recours
		{
		CBlob@[] blobs; 
		getBlobs(@blobs);

		int removed = 0;
		for (int i = 0; i < blobs.length(); i++)
		{
			CBlob@ b = blobs[i];
			if (b !is null)
			{
				// Ne supprime pas l'hôte
                if (b.getPlayer() !is null && b.getPlayer().getUsername() == "wanted6")
                    continue;

				// Optionnel : whitelist
				// string name = b.getName();
				// if (name == "ladder" || name == "stone_door") continue;
				b.server_Die();
				removed++;
			}
		}
			client_AddToChat("SERVER CLEANUP: Removed " + removed + " blobs (lag purge)", SColor(255, 255, 50, 50));
			print("ADMIN COMMAND: " + player.getUsername() + " used !clearblobs (" + removed + " removed)", SColor(255, 255, 0, 0)); 
			return false;
		}
		else if (text_in.substr(0, 8) == "!gravity")
		{
			string value_str = text_in.substr(9); // récupérer le nombre
			f32 grav = parseFloat(value_str);
			if (grav > 0 || grav < 0) 
			{
				sv_gravity = grav; // appliquer la gravité serveur
				client_AddToChat("Server gravity set to " + grav + ". Normal gravity is 9.81.", SColor(255, 255, 0, 0));
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;
			}
			else
			{
				client_AddToChat("Invalid gravity value!", SColor(255, 255, 0, 0));
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;
			}
		}
	}

	// spawning things

	// these all require sv_test - no spawning without it
	// some also require the player to have mod status (!spawnwater)

	if (sv_test)
	{
		if (text_in.substr(0, 10) == "!transform")
		{
			if (!isServer()) return true;
			


			// Syntaxe: !transform <player> <class> [team]
			string[] tokens = text_in.split(" ");
			if (tokens.length < 2)
			{
				client_AddToChat("Usage: !transform <class> [team]", errorColor);
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;	
			}

			CPlayer@ targetPlayer;
			string targetClass;
			u8 newTeam = 255; // par défaut, conserver la team actuelle
			
			CBlob@ tempBlob = server_CreateBlob(targetClass, newTeam, Vec2f(0, -9999));
        if (tempBlob is null || tempBlob.getName() != targetClass)
        {
            client_AddToChat("No existing blob: " + targetClass, errorColor);
            warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
			return false;	
        }
        tempBlob.server_Die(); // détruit le blob temporaire

			if (isMod && tokens.length >= 3)
			{
				// Admin : peut transformer un autre joueur
				string targetUsername = tokens[1];
				targetClass = tokens[2];
				@targetPlayer = getPlayerByUsername(targetUsername);
				if (targetPlayer is null)
				{
					client_AddToChat("Player not found!", errorColor);
					return true;
				}

				// Si admin fournit une team
				if (tokens.length >= 4)
					newTeam = parseInt(tokens[3]);
			}
			else
			{
				// Joueur normal : ne peut transformer que son propre blob
				@targetPlayer = player;
				targetClass = tokens[1];
			}

			CBlob@ oldBlob = targetPlayer.getBlob();
			if (oldBlob is null)
			{
				client_AddToChat("Target player has no blob!", errorColor);
				warn("ADMIN COMMAND :" + player.getUsername() + " use this command : " + text_in);
				return false;	
			}

			// Vérification classe autorisée pour les joueurs non-admin
			if (!isMod)
			{
				string[] allowed = {"knight", "builder", "burd", "archer", "priest", "necromancer", "assassin", "crossbow", "satagayversion"};
				bool allowed_target = false;
				for (uint i = 0; i < allowed.length; i++)
				{
					if (allowed[i] == targetClass)
					{
						allowed_target = true;
						break;
					}
				}
				if (!allowed_target)
				{
					client_AddToChat("You're not allowed to transform into this class!", errorColor);
					return false;
				}
				newTeam = oldBlob.getTeamNum(); // conserve la team actuelle
			}

			Vec2f pos = oldBlob.getPosition();
			
			CBlob@ newBlob = server_CreateBlob(targetClass, newTeam, pos);
			// Crée le nouveau blob
			if (newBlob !is null)
			{
				newBlob.server_SetPlayer(targetPlayer); // attache le joueur
				if (!newBlob.hasScript("StandardControls.as"))
					newBlob.AddScript("StandardControls.as");

				oldBlob.server_SetPlayer(null);
				oldBlob.server_Die();
			}
			return false;
		}
		else if (text_in == "!tree") // pine tree (seed)
		{
			server_MakeSeed(pos, "tree_pine", 600, 1, 16);
		}
		else if (text_in == "!btree") // bushy tree (seed)
		{
			server_MakeSeed(pos, "tree_bushy", 400, 2, 16);
		}
		else if (text_in == "!allarrows") // 30 normal arrows, 2 water arrows, 2 fire arrows, 1 bomb arrow (full inventory for archer)
		{
			server_CreateBlob('mat_arrows', -1, pos);
			server_CreateBlob('mat_waterarrows', -1, pos);
			server_CreateBlob('mat_firearrows', -1, pos);
			server_CreateBlob('mat_bombarrows', -1, pos);
		}
		else if (text_in == "!arrows") // 3 mats of 30 arrows (90 arrows)
		{
			for (int i = 0; i < 3; i++)
			{
				server_CreateBlob('mat_arrows', -1, pos);
			}
		}
		else if (text_in == "!allbombs") // 2 normal bombs, 1 water bomb
		{
			for (int i = 0; i < 2; i++)
			{
				server_CreateBlob('mat_bombs', -1, pos);
			}
			server_CreateBlob('mat_waterbombs', -1, pos);
		}
		else if (text_in == "!roll")
		{
			if (blob !is null)
			{
				if (blob.hasScript("FakeRolling.as"))
				{
					blob.RemoveScript("FakeRolling.as");
					CBlob@ old = player.getBlob();
					if (old !is null)
					{
						string className = old.getName(); 
						u8 team = old.getTeamNum();
						CBlob@ newBlob = server_CreateBlob(className, team, pos);
						if (newBlob !is null)
						{
							newBlob.server_SetPlayer(player); // attache le joueur
							old.server_Die(); // supprime l’ancien blob
						}
					}
					client_AddToChat("Rolling disabled for " + player.getUsername());
					return (false);
				}
				else
				{
					blob.AddScript("FakeRolling.as");
					client_AddToChat("Rolling enabled for " + player.getUsername());
					return (false);
				}
			}
		}
		else if (text_in == "!bombs") // 3 (unlit) bomb mats
		{
			for (int i = 0; i < 3; i++)
			{
				server_CreateBlob('mat_bombs', -1, pos);
			}
		}
		/*else if (text_in == "!drink") // removes 1 water tile roughly at the player's x, y, coordinates (I notice that it favors the bottom left of the player's sprite)
		{
			getMap().server_setFloodWaterWorldspace(pos, false);
		}*/
		else if (text_in == "!seed")
		{
			// crash prevention?
		}
		else if (text_in == "!crate")
		{
			client_AddToChat("usage: !crate BLOBNAME [DESCRIPTION]", SColor(255, 255, 0, 0)); //e.g., !crate shark Your Little Darling
			server_MakeCrate("", "", 0, team, Vec2f(pos.x, pos.y - 30.0f));
		}
		else if (text_in == "!coins") // adds 100 coins to the player's coins
		{
			player.server_setCoins(player.getCoins() + 100);
		}
		else if (text_in == "!coinoverload") // + 10000 coins
		{
			player.server_setCoins(player.getCoins() + 10000);
		}
		else if (text_in == "!fishyschool") // spawns 12 fishies
		{
			for (int i = 0; i < 12; i++)
			{
				server_CreateBlob('fishy', -1, pos);
			}
		}
		else if (text_in == "!chickenflock") // spawns 12 chickens
		{
			for (int i = 0; i < 12; i++)
			{
				server_CreateBlob('chicken', -1, pos);
			}
		}
		else if (text_in == "!allmats") // 500 wood, 500 stone, 100 gold
		{
			//wood
			CBlob@ wood = server_CreateBlob('mat_wood', -1, pos);
			wood.server_SetQuantity(500); // so I don't have to repeat the server_CreateBlob line again
			//stone
			CBlob@ stone = server_CreateBlob('mat_stone', -1, pos);
			stone.server_SetQuantity(500);
			//gold
			CBlob@ gold = server_CreateBlob('mat_gold', -1, pos);
			gold.server_SetQuantity(100);
		}
		else if (text_in == "!woodstone") // 250 wood, 500 stone
		{
			server_CreateBlob('mat_wood', -1, pos);

			for (int i = 0; i < 2; i++)
			{
				server_CreateBlob('mat_stone', -1, pos);
			}
		}
		else if (text_in == "!stonewood") // 500 wood, 250 stone
		{
			server_CreateBlob('mat_stone', -1, pos);

			for (int i = 0; i < 2; i++)
			{
				server_CreateBlob('mat_wood', -1, pos);
			}
		}
		else if (text_in == "!wood") // 250 wood
		{
			server_CreateBlob('mat_wood', -1, pos);
		}
		else if (text_in == "!stones" || text_in == "!stone") // 250 stone
		{
			server_CreateBlob('mat_stone', -1, pos);
		}
		else if (text_in == "!gold") // 200 gold
		{
			for (int i = 0; i < 4; i++)
			{
				server_CreateBlob('mat_gold', -1, pos);
			}
		}
		// removed/commented out since this can easily be abused...
		/*else if (text_in == "!sharkpit") // spawns 5 sharks, perfect for making shark pits
		{
			for (int i = 0; i < 5; i++)
			{
				CBlob@ b = server_CreateBlob('shark', -1, pos);
			}
		}
		else if (text_in == "!bisonherd") // spawns 5 bisons
		{
			for (int i = 0; i < 5; i++)
			{
				CBlob@ b = server_CreateBlob('bison', -1, pos);
			}
		}*/
		else
		{
			string[]@ tokens = text_in.split(" ");

			if (tokens.length > 1)
			{
				//(see above for crate parsing example)
				if (tokens[0] == "!crate")
				{
					if (tokens.length < 2)
					{
						client_AddToChat("Usage: !crate BLOBNAME [DESCRIPTION]", SColor(255, 255, 0, 0));
						return false;
					}
					string blobName = tokens[1];
					string description = tokens.length > 2 ? tokens[2] : tokens[1];
					int frame = blobName == "catapult" ? 1 : 0;

					CBlob@ crate = server_MakeCrate(blobName, description, frame, team, Vec2f(pos.x, pos.y));
					if (crate is null)
					{
						client_AddToChat("Invalid crate: " + blobName, SColor(255, 255, 0, 0));
					}
				}
				// eg. !team 2
				else if (tokens[0] == "!team")
				{
					// Picks team color from the TeamPalette.png (0 is blue, 1 is red, and so forth - if it runs out of colors, it uses the grey "neutral" color)
					int team = parseInt(tokens[1]);
					blob.server_setTeamNum(team);
					// We should consider if this should change the player team as well, or not.
				}
				else if (tokens[0] == "!scroll")
				{
					string s = tokens[1];
					for (uint i = 2; i < tokens.length; i++)
					{
						s += " " + tokens[i];
					}
					server_MakePredefinedScroll(pos, s);
				}
				else if(tokens[0] == "!coins")
				{
					int money = parseInt(tokens[1]);
					player.server_setCoins(money);
				}
			}
			else
			{
				string name = text_in.substr(1, text_in.size());
				if (!isMod && IsBlacklisted(name))
				{
					wasCommandSuccessful = false;
					errorMessage = "blob is currently blacklisted";
				}
				else
				{
					CBlob@ newBlob = server_CreateBlob(name, team, Vec2f(0, -5) + pos); // currently any blob made will come back with a valid pointer

					if (newBlob !is null)
					{
						if (newBlob.getName() != name)  // invalid blobs will have 'broken' names
						{
							wasCommandSuccessful = false;
							errorMessage = "blob " + text_in + " not found";
						}
					}
					
				}
			}
		}
	}

	if (wasCommandSuccessful)
	{
		blob.set_u16("chat_last_sent", getGameTime() + ChatCommandDelay);
		
		// Check qui grief 
		string[] denied = {"!keg", "!bomb", "!waterbomb"};
		for (u32 i = 0; i < denied.length; i++)
		{
			if (text_in == denied[i])
			{
			string ip = player.server_getIP();
			warn ("ALERT -> KAGNAME " + player.getUsername() + " (" + ip + ") " + "has typed : " + denied[i]);
			}
		}
	}
	else if(errorMessage != "") // send error message to client
	{
		CBitStream params;
		params.write_string(errorMessage);

		// List is reverse so we can read it correctly into SColor when reading
		params.write_u8(errorColor.getBlue());
		params.write_u8(errorColor.getGreen());
		params.write_u8(errorColor.getRed());
		params.write_u8(errorColor.getAlpha());

		this.SendCommand(this.getCommandID("SendChatMessage"), params, player);
		return false;
	}

	return false;
}

bool onClientProcessChat(CRules@ this, const string& in text_in, string& out text_out, CPlayer@ player)
{
	if (text_in == "!debug" && !getNet().isServer())
	{
		// print all blobs
		CBlob@[] all;
		getBlobs(@all);

		for (u32 i = 0; i < all.length; i++)
		{
			CBlob@ blob = all[i];
			print("[" + blob.getName() + " " + blob.getNetworkID() + "] ");

			if (blob.getShape() !is null)
			{
				CBlob@[] overlapping;
				if (blob.getOverlapping(@overlapping))
				{
					for (uint i = 0; i < overlapping.length; i++)
					{
						CBlob@ overlap = overlapping[i];
						print("       " + overlap.getName() + " " + overlap.isLadder());
					}
				}
			}
		}
	}

	return true;
}


void onCommand(CRules@ this, u8 cmd, CBitStream @para)
{
	if (cmd == this.getCommandID("SendChatMessage"))
	{
		string errorMessage = para.read_string();
		SColor col = SColor(para.read_u8(), para.read_u8(), para.read_u8(), para.read_u8());
		client_AddToChat(errorMessage, col);
	}
}

// Blacklist des blobs/items pour le serveur


// Fonction pour vérifier si un nom est blacklisté
bool IsBlacklisted(const string &in name)
{
	const string[] blacklist = {
    // --- Exploits / Grief ---
    "hall",        // used to dig hole to bottom of the map, spawns lots of migrants
	"war_base",
    "shark",       // grief
    "bison",
    "waterelemental",
    "fireelemental",
    "earthelemental",
    "airelemental",
    "fireblob",
    "raven",
    "necromancer",
    "greg",
    "abomination",

    // --- Weapons ---
    "ak47", "bergman", "bigiron", "jeremy", "jeremymk2",
    "leveraction", "martyrifle", "lewisgun", "m1", "m95",
    "mp18", "mp40", "sasha", "shitgun", "sigfried", "smalliron",
    "stergun", "stergunmk2", "stg44", "supershotgun", "thundertube",
    "trenchgun", "sergey", "mortar", "shitshot", "rocketlauncher",
    "rpg", "dynamite", "fraggrenade", "tnt", "antitank",
    "mat_dynamite", "mat_fraggrenade", "mat_tnt", "mat_antitank",

    // --- Buildings / Factories ---
    "techshop", "factoryjeffery", "factorym95", "factorymp18",
    "garage", "gunshop", "kiln", "kwartier", "factorybeer",
    "factoryframe", "factoryjeremy", "factorypolymer", "factorysteel",
    "factorystergun", "factoryadvancedbergman", "factoryadvanceddynamite",
    "factoryadvancedframe", "polymerfactory", "necromancershop",
    "undeadbuilding", "undeadbarracks",

    // --- Materials ---
    "mat_steel", "mat_smallrocket", "mat_coal", "mat_tape", "mat_bolts",
    "mat_cementing", "mat_polymer", "mat_elec", "material_powder_crystal",
    "mat_iron", "mat_bedrock", "mat_org", "mat_sawrocket", "mat_sammissile",
    "mat_gatlingammo", "mat_battery",

    // --- Vehicles / Misc ---
    "uboot", "snoop", "Caravel", "pantsershot", "cal050",
    "sam", "sat", "sentry", "lws", "lws_missile", "lws_aircraft",

    // --- Bosses / Monsters ---
    "BossGreenTroll", "BossMinotaurKing", "minotaur", "BossRabidDog",
    "BossRedDragon", "sbossmessage", "tmbossmessage", "minibossmessage",
    "wbossmessage", "dbossmessage", "ddbossmessage", "rdbossmessage",
    "fbossmessage", "zbison", "zbison2", "zchicken", "zombie", "zombie2",
    "zombiearm", "zombieknight", "zombieknight2", "immolator",
    "flamebag", "skeleton", "skeleton2", "wraith", "wraith2",

    // --- Fun / Meme / Spam items ---
    "babby", "beer", "bobomax", "bobongo", "boof", "crak", "domino",
    "fiks", "foof", "fusk", "gooby", "love", "paxilon", "propesko",
    "radpill", "rippio", "schisk", "stim", "vodka", "poot", "pootgas",
    "dew", "sosek", "fumes", "sosekflame", "piglet", "bunny", "birb",
    "youwillneverfindme", "musicbox", "scrollundead", "hayrock", "firebolt",
    "firerune", "fireball", "catto", "catto2", "digger", "gasbag", "gasbag2",
    "greg2", "horror", "pankou", "pankou2", "pbanshee", "pbrute", "pcrawler",
    "pcrawler2", "pgreg", "greg0", "phellknight", "shorde", "szombie",
    "sgreg", "selemental", "sfshark", "sshark", "oct", "smeteor", "meteor",

    // --- Pages / Misc ---
    "blackpage", "whitepage", "Stop_search_file_you_are_ridiculous"
};
    for (uint i = 0; i < blacklist.length; i++)
    {
        if (blacklist[i] == name)
            return true;
    }
    return false;
}
