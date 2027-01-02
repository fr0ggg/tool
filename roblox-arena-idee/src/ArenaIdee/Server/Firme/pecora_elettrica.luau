-- PECORA ELETTRICA (stella N, summon): le pecorelle robot caricano come sempre e chi le tocca si addormenta.
-- Ogni tanto una si ferma, fa "BIP!" e si scrolla la lana di dosso: i batuffoli volano via e si posano tutti
-- attorno ai piedi del nemico come una nebbiolina morbida (il cerchio e' l'avviso), "Zzz...", e lui crolla dal
-- sonno. Ma la pecorella e' rimasta tutta pelata, d'acciaio lucido, e trema: "BRRR! LA MIA LANA!". Prende la
-- rincorsa e gli da' una testata per riprendersela, "TOC!", e i batuffoli le tornano addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOL = Color3.fromRGB(250, 250, 245)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local SLEEP = Color3.fromRGB(150, 170, 255)
	local NW = 6

	local function shear(me, t, rec)
		local model = me.model
		if rec.woolBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[3] or WOOL
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, SLEEP)
		rec.woolBusy = true
		S.hold(me, 2.9)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local h = math.clamp(me.height or 3, 2, 6)
		local L = 2.9
		local puffs = {}
		for i = 1, NW do
			local s = 1 + (i % 3) * 0.3
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = cW, mat = "Fabric", life = L })
		end
		-- mode: "back" (sulla schiena), "out" (verso il nemico), "fog" (ai suoi piedi), "home" (di nuovo addosso)
		local st = { mode = "back", t0 = G.now() }
		local function spot(i, tt)
			local a = i * 2.4
			return T + Vector3.new(math.cos(a) * (1.4 + (i % 2)), 0.5 + math.sin(tt * 2 + i) * 0.15, math.sin(a) * (1.4 + (i % 2)))
		end
		local function back(i)
			return me.pos + UP * (h * 0.7) + Vector3.new(math.cos(i) * 0.6, (i % 2) * 0.3, math.sin(i) * 0.6)
		end
		S.loop(function(dt, tt)
			if not (puffs[1].Parent and me.alive) then
				return false
			end
			local a = math.min(1, (G.now() - st.t0) / 0.5)
			for i = 1, NW do
				local p
				if st.mode == "out" then
					p = back(i):Lerp(spot(i, tt), a) + UP * math.sin(a * math.pi) * 4
				elseif st.mode == "fog" then
					p = spot(i, tt)
				elseif st.mode == "home" then
					p = spot(i, tt):Lerp(back(i), a) + UP * math.sin(a * math.pi) * 3
				else
					p = back(i)
				end
				puffs[i].CFrame = CFrame.new(p)
			end
			return true
		end, L)
		S.say(model, "BIP! LANA, VAI!", cS, 0.5)
		S.seq({
			{ 0.25, function()
				st.mode = "out"
				st.t0 = G.now()
				S.warn(T, 4, 0.9, c)
			end },
			{ 0.8, function()
				st.mode = "fog"
				S.show("smoke", T + UP * 0.5, { c = cW, n = 6, r = 3 })
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("glyphs", T + UP * 3, { tx = "Z", c = c, n = 5, mode = "rise" })
				S.say(T + UP * 3, "Zzz...", c, 0.6)
				local _, list = S.hit(me, T, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.2)
				end
			end },
			{ 1.3, function()
				if not model.Parent then
					return
				end
				S.say(model, "BRRR! LA MIA LANA!", cS, 0.7)
				S.show("glyphs", model, { tx = "~", c = cS, n = 4 })
				S.pose(model, "Tail", CFrame.Angles(0.6, 0, 0), 0.1)
				S.warn(T, 3.6, 0.75, cS)
			end },
			{ 2.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local stop = T - me.facing * 1.5
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(stop, a))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 6, { tx = "TOC!", c = cS, size = 1.3 })
					S.fx("thud", { pos = T, r = 3.6 })
					S.hit(me, T, 3.6, 7 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
					st.mode = "home"
					st.t0 = G.now()
				end)
			end },
			{ 2.75, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.2)
					S.say(model, "AH, CHE CALDUCCIO. BIP.", cW, 0.6)
				end
				for i = 1, NW do
					S.remove(puffs[i])
				end
				rec.woolBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 26, pause = 2.6, next = G.now() + 0.5, fn = function(me, t)
				return shear(me, t, rec)
			end }
		end,
	}
end
