-- MONTONE (stella J, summon): il montone carica a cornate come sempre. Ogni tanto si pianta e si STROFINA
-- la lana sul prato avanti e indietro ("FRUSC FRUSC!"): il vello si gonfia come una nuvola elettrica che
-- crepita di scintille. A terra si accende la corsia verso il nemico, poi parte a testa bassa: "ZZZAP!",
-- la cornata scarica tutta l'elettricita' statica e chi viene preso resta stordito con i capelli dritti.
-- Poi il vello si sgonfia di colpo: "BEEE... PFFF".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPARK = Color3.fromRGB(255, 240, 120)
	local WOOL = Color3.fromRGB(250, 245, 230)
	local OFFS = {
		Vector3.new(0, 1.1, 0), Vector3.new(0.8, 0.8, 0.6), Vector3.new(-0.8, 0.8, 0.6),
		Vector3.new(0.7, 0.9, -0.6), Vector3.new(-0.7, 0.9, -0.6),
	}

	local function zap(me, t, rec)
		if rec.zapBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SPARK)
		local wool = (item.colors[1] or WOOL):Lerp(WOOL, 0.65)
		local hgt = math.clamp(S.height(me.model) / 3, 0.7, 2)
		rec.zapBusy = true
		S.hold(me, 2.3)
		local from = me.pos
		local d = G.flatDir(from, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local puffs = {}
		for i = 1, #OFFS do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = wool, mat = "Fabric", life = 2.4 })
		end
		local st = { puff = 0, rub = true }
		S.loop(function(dt, tt)
			if not (puffs[1].Parent and me.alive and me.model and me.model.Parent) then
				return false
			end
			if st.rub then
				me.pos = from + side * math.sin(tt * 22) * 0.7
				me.facing = d
			end
			local cf = S.cf(me.model)
			for i = 1, #puffs do
				local s = (1.2 + 1.4 * st.puff + math.sin(tt * 30 + i) * 0.15 * st.puff) * hgt
				puffs[i].Size = Vector3.new(s, s, s)
				puffs[i].CFrame = CFrame.new(cf:PointToWorldSpace(OFFS[i] * hgt))
			end
			return true
		end, 2.4)
		S.say(me.model, "FRUSC FRUSC!", wool, 0.8)
		S.anim(0.9, function(a)
			st.puff = S.ease.out(a)
		end)
		local P, B
		S.seq({
			{ 0.3, function()
				if me.model and me.model.Parent then
					S.show("sparkle", me.model, { c = c, n = 6 })
				end
			end },
			-- la corsia: il bersaglio resta fermo da qui in poi
			{ 0.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				P = S.ground(t.alive and G.pos(t) or (from + d * 12))
				d = G.flatDir(from, P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				B = P + d * 4
				local A = S.ground(from)
				local len = (B - A).Magnitude
				S.part({ size = Vector3.new(3, 0.1, len), cf = S.face((A + B) / 2 + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.8 })
				S.warn(P, 3, 0.75, c)
				S.show("glyphs", me.model, { tx = "ZZZ", c = c, n = 6, mode = "burst" })
			end },
			-- ZZZAP! carica e scarica
			{ 1.25, function()
				st.rub = false
				if not (P and S.alive(rec) and me.alive) then
					return
				end
				S.show("label", me.pos + UP * 6, { tx = "ZZZAP!", c = c, size = 1.2 })
				local A = me.pos
				local seen, last = {}, A + UP * 2
				S.anim(0.3, function(a)
					if not me.alive then
						return
					end
					me.pos = A:Lerp(B, a)
					me.facing = d
					local p = me.pos + UP * 2
					local hit = S.sweep(me, last, p, 2.4, 9 * k, { knock = 35, up = 10, stun = 0.8, fx = item.fx, bag = rec }, seen)
					for j = 1, #hit do
						S.fx("bolt", { c = c, from = p + UP * 2, to = G.pos(hit[j]) + UP * 2 })
						S.show("glyphs", hit[j], { tx = "!!", c = c, n = 5, mode = "rise" })
					end
					last = p
				end)
			end },
			-- il vello si sgonfia
			{ 1.75, function()
				if me.model and me.model.Parent then
					S.say(me.model, "BEEE... PFFF", wool, 0.8)
				end
				S.anim(0.35, function(a)
					st.puff = 1 - a * 1.3
				end, function()
					for i = 1, #puffs do
						S.fade(puffs[i], 0.25)
					end
				end)
			end },
			{ 2.3, function()
				rec.zapBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 32,
				pause = 2.3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return zap(me, t, rec)
				end,
			}
		end,
	}
end
