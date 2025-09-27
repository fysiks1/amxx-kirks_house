#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <fakemeta>

new g_entSpawns[2][68] // info_player_allies x 68, info_player_axis x 68
new g_szSpawnOrigins[2][68][20]
new g_iSpawns[2]
new g_entObject[10] // dod_object x 10
new g_entControlPoints[10] // dod_control_point x 10
new g_entScore[2] // dod_score_ent x 2

new g_iObjectCount = 0
new g_iControlPointsCount = 0

new g_iState = 0

public plugin_init()
{
	register_plugin("Switch Teams kirks_house", "1.0", "Fysiks")
	register_event("HLTV", "event_new_round", "a", "1=0", "2=0")
}

public pfn_keyvalue(entid)
{
	static szClassName[32], szKeyName[32], szValue[32], team = 0
	szClassName[0] = 0, szKeyName[0] = 0, szValue[0] = 0
	copy_keyvalue(szClassName, charsmax(szClassName), szKeyName, charsmax(szKeyName), szValue, charsmax(szValue))

	if( equal(szClassName, "dod_score_ent") )
	{
		if( equal(szKeyName, "team") )
		{
			switch( szValue[0] )
			{
				case '1': g_entScore[0] = entid
				case '2': g_entScore[1] = entid
			}
		}
	}
	else if( equal(szClassName, "info_player_a", 13) )
	{
		team = !!(szClassName[13] == 'x')
		
		if( equal(szKeyName, "origin") )
		{
			g_entSpawns[team][g_iSpawns[team]] = entid
			copy(g_szSpawnOrigins[team][g_iSpawns[team]], charsmax(g_szSpawnOrigins[][]), szValue)
			g_iSpawns[team]++
		}
	}
	else if( equal(szValue, "dod_object") && equal(szKeyName, "classname") )
	{
		g_entObject[g_iObjectCount] = entid
		g_iObjectCount++
	}
	else if( equal(szClassName, "dod_control_point") && equal(szKeyName, "point_name") )
	{
		g_entControlPoints[g_iControlPointsCount++] = entid
	}
}

public event_new_round()
{
	set_map(g_iState)
	g_iState = !g_iState
}

public set_map(iState)
{
	new i
	iState = !!iState
	
	// info_player_[axis|allies]
	// swap spawns
	new count = min(g_iSpawns[0], g_iSpawns[1]) // Need to figure out the unequal number of spawns . . .
	for(i = 0; i < count; i++)
	{
		fm_set_kvd(g_entSpawns[0][i], "origin", g_szSpawnOrigins[iState][i], "info_player_allies")
		
		fm_set_kvd(g_entSpawns[1][i], "origin", g_szSpawnOrigins[!iState][i], "info_player_axis")
	}
		
}

stock fm_set_kvd(entity, const key[], const value[], const class[])
{
	set_kvd(0, KV_ClassName, class)
	set_kvd(0, KV_KeyName, key)
	set_kvd(0, KV_Value, value)
	set_kvd(0, KV_fHandled, 0)

	return dllfunc(DLLFunc_KeyValue, entity, 0)
}
