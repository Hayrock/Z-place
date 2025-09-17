// Version ultra-simple sans MaterialCommon.as
void MakeMat(CBlob@ caller, Vec2f worldPoint, const string& in name, int quantity)
{
    if (!isServer()) return;
    
    print("MakeMat appelé: " + name + " x" + quantity);
    
    for (int i = 0; i < quantity; i++)
    {
        CBlob@ item = server_CreateBlob(name);
        if (item !is null)
        {
            item.setPosition(worldPoint);
            item.server_setTeamNum(caller.getTeamNum());
            
            if (!caller.server_PutInInventory(item))
            {
                // Drop si inventaire plein
                item.setPosition(caller.getPosition() + Vec2f((i * 8) - 20, -10));
            }
            print("Créé: " + name);
        }
        else
        {
            print("ERREUR: Impossible de créer " + name);
            // Essayez avec des noms alternatifs
            print("Vérifiez que le fichier " + name + ".cfg existe");
        }
    }
}