-- IDRA (stella C): l'idra si impenna e le teste prendono la mira insieme: a terra si accendono tre
-- ventagli di colore diverso (arancio, azzurro, verde). Poi sputano tutte e tre nello stesso istante:
-- FUOCO che brucia, GHIACCIO che rallenta, VELENO che fa male nel tempo. La regola dell'idra: se l'hai
-- ferita dall'ultima volta, "SNAP!... SPUNTANO DUE!": le crescono due teste in piu' (palle su colli che
-- ondeggiano), e ogni testa in piu' sputa un altro ventaglio al turno dopo (fino a quattro in piu').
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local KINDS = {
		{ c = Color3.fromRGB(255, 120, 30), fx = { fire = true }, opt = "burn", word = "FUOCO!" },
		{ c = Color3.fromRGB(120, 210, 255), fx = { ice = true }, opt = "slow", word = "GHIACCIO!" },
		{ c = Color3.fromRGB(130, 230, 70), fx = { poison = true }, opt = "poison", word = "VELENO!" },
	}

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	-- teste in piu' che ondeggiano sul dorso (un solo ciclo per idra)
	local function sprout(me, rec, st)
		local model = me.model
		local n = #st.heads
		for j = 1, 2 do
			if #st.heads >= 4 then
				break
			end
			local kind = KINDS[((n + j - 1) % 3) + 1]
			local neck = S.part({ size = Vector3.new(0.7, 3, 0.7), color = rec.item.colors[1] or kind.c, life = 30 })
			local head = S.part({ size = Vector3.new(1.4, 1.4, 1.4), shape = "Ball", color = kind.c, life = 30 })
			st.heads[#st.heads + 1] = { neck = neck, head = head, kind = kind, off = (#st.heads % 2 == 0) and 1 or -1, born = G.now() }
		end
		S.say(model, "SNAP!... SPUNTANO DUE!", Color3.fromRGB(200, 255, 150), 1.4)
		S.fx("spawn", { pos = me.pos + UP * (me.height or 6), r = 3, c = KINDS[3].c })
		if st.looping then
			return
		end
		st.looping = true
		S.loop(function(dt, t)
			if not (me.alive and model.Parent and S.alive(rec)) then
				for i = 1, #st.heads do
					S.remove(st.heads[i].neck)
					S.remove(st.heads[i].head)
				end
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local side = Vector3.new(-f.Z, 0, f.X)
			local h = (me.height or 6) * 0.7 + (me.hover or 0)
			for i = 1, #st.heads do
				local hd = st.heads[i]
				local grow = math.min(1, (G.now() - hd.born) / 0.5)
				local root = me.pos + UP * h + side * hd.off * (1 + i * 0.4) + f * 0.5
				local tip = root + UP * 3 * grow + side * hd.off * 1.2 + f * (1.5 + math.sin(t * 3 + i) * 0.6)
				hd.neck.Size = Vector3.new(0.7, math.max(0.2, (tip - root).Magnitude), 0.7)
				hd.neck.CFrame = CFrame.lookAt((root + tip) / 2, tip) * CFrame.Angles(math.pi / 2, 0, 0)
				hd.head.CFrame = CFrame.new(tip)
			end
			return true
		end, 40)
	end

	local function volley(me, t, rec, st)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		-- ferita dall'ultima volta? spuntano due teste
		local hp = G.getHp(me) or 0
		if st.lastHp and hp < st.lastHp - 5 then
			sprout(me, rec, st)
		end
		st.lastHp = hp
		S.hold(me, 1.8)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local from = me.pos + UP * ((me.height or 6) * 0.6)
		-- un ventaglio per testa: le tre principali + le teste in piu'
		local shots = {}
		for i = 1, 3 do
			shots[#shots + 1] = { kind = KINDS[i], ang = math.rad((i - 2) * 35) }
		end
		for i = 1, #st.heads do
			shots[#shots + 1] = { kind = st.heads[i].kind, ang = math.rad(st.heads[i].off * (50 + i * 8)) }
		end
		for i = 1, #shots do
			local d = rotY(dir, shots[i].ang)
			shots[i].dir = d
			S.warn(S.ground(from + d * 9), 5, 0.7, shots[i].kind.c)
		end
		S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
		S.say(model, "SSSHHH...", KINDS[3].c, 0.7)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.1)
				for i = 1, #shots do
					local s = shots[i]
					local opts = { fx = s.kind.fx, knock = 15, bag = rec }
					if s.kind.opt == "burn" then
						opts.burn = 2
					elseif s.kind.opt == "slow" then
						opts.slow = 2
					end
					S.fx("cone", { from = from, dir = s.dir, range = 18, c = s.kind.c })
					local n = S.cone(me, from, s.dir, 18, 35, 4 * k, opts)
					if n > 0 then
						S.show("label", S.ground(from + s.dir * 10) + UP * 4, { tx = s.kind.word, c = s.kind.c })
					end
				end
			end },
			{ 1.4, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local st = { heads = {} }
			u.special = {
				every = 5,
				range = 18,
				pause = 1.5,
				fn = function(me, t)
					return volley(me, t, rec, st)
				end,
			}
		end,
	}
end
