
namespace Hitters2
{
	shared enum hits
	{
		nothing = 0,

		// Dégâts environnementaux
		crush = 1,          // Écrasement
		fall,           // Chute
		water,          // Dégâts d'eau
		water_stun, //splash
		water_stun_force, //splash
		drown,          // Noyade
		fire,           // Dégâts de feu initial
		burn,           // Dégâts de brûlure continue
		flying,         // Dégâts en vol
    
		// Dégâts des personnages
		stomp,          // Écrasement par saut
		suicide = 11,        // Auto-destruction
    
		// Dégâts naturels
		bite,           // Morsure
	
    
		// Dégâts des classes
		builder,        // Outils du constructeur
	
		//knight
		sword,
		shield,
		bomb,
		
		//archer
		stab,           // Coup de poignard
    
		// Projectiles
		arrow,          // Flèches normales
		bomb_arrow,
		ballista,       // Projectiles de baliste
    
		//cata
		cata_stones,
		cata_boulder,
		boulder,

		//siege
		ram,

		// explosion
		explosion,
		keg,
		mine,
		mine_special,
    
		// Pièges
		spikes,         // Piques
    
		// Machines
		saw,            // Scie
		drill,
    
		// Spéciaux
		muscles,        // Dégâts de force brute

		   
		suddengib,      // Destruction instantanée
    
		// Nouveaux types de dégâts
		cannon,         // Canon
		mega_bomb,      // Méga bombe
		explosive_trap, // Piège explosif
		wooden_spikes,  // Piques en bois
		energy,
    
		chainsaw,       // Tronçonneuse
		mega_drill,     // Méga foreuse
    
		// Orbes magiques
		orb,            // Orbe basique
		fire_orb,       // Orbe de feu
		bomb_orb,       // Orbe explosive
		water_orb,      // Orbe d'eau
    
		// Créatures
		bison,          // Bison
		shark,          // Requin
		skeleton,       // Squelette
		zombie,         // Zombie
    
		// Environnement spécial
		chaparral,       // Végétation dense
		wizexplosion,

		bullet = 100,
		bullet_low_cal = 100,
		bullet_high_cal,
		shotgun,
		railgun_lance,
		plasma,
		forcefield,
		electric,
		radiation,
		nanobot,
		magix,
		staff,
		hammer,
		foof,
		poison,
		disease
	};
}
