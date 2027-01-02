-- FORMICA TAGLIAFOGLIE (stella N, shoot): le formiche sparano pezzetti di foglia affilati come sempre.
-- Ogni tanto una grida "FOGLIE IN ARRIVO!" e i pezzetti, invece di tagliare, si APPICCICANO addosso al
-- nemico (il cerchio e' l'avviso): ora sembra un cespuglio che cammina. Due formichine corrono da lui,
-- "...UNA PIANTA?", e cominciano a potarlo, "ZAC! ZAC!" (cerchio prima di ogni sforbiciata). Poi si
-- guardano: "NON E' UNA FOGLIA!", le foglie saltano via tutte insieme e loro lo scaraventano lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 170, 60)
	local VEIN = Color3.fromRGB(190, 230, 140)
	local ANT = Color3.fromRGB(150, 60, 30)
	local NL = 6

	local function snip(me, t, rec)
		local model = me.model
		if rec.leafBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.leafBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[2] or LEAF
		local cA = item.colors[1] or ANT
		local c = G.fxColor(item.fx, cL)
		local L = 3.2
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local fd = G.flatDir(me.pos, P)
		if fd.Magnitude < 0.1 then
			fd = Vector3.new(0, 0, -1)
		end
		me.facing = fd
		-- i pezzetti di foglia: volano e poi restano attaccati attorno al nemico
		local leaves = {}
		for i = 1, NL do
			local a = i / NL * math.pi * 2
			leaves[i] = {
				p = S.part({ size = Vector3.new(1.4, 0.15, 1.8), color = (i % 2 == 0) and cL or VEIN, mat = "Grass", life = L,
					cf = CFrame.new(me.pos + UP * 2) }),
				off = Vector3.new(math.cos(a) * 1.3, 1 + (i % 3) * 1.1, math.sin(a) * 1.3),
				stuck = false,
			}
		end
		local helpers = {}
		for i = 1, 2 do
			helpers[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.3), color = cA, life = L, cf = CFrame.new(me.pos) }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cA, life = L, cf = CFrame.new(me.pos) }),
				pos = me.pos,
				look = fd,
			}
		end
		local tp = P
		S.loop(function(dt, tt)
			if not leaves[1].p.Parent then
				return false
			end
			if t.alive then
				tp = S.ground(G.pos(t))
			end
			for i = 1, NL do
				local lf = leaves[i]
				if lf.stuck and lf.p.Parent then
					lf.p.CFrame = CFrame.new(tp + lf.off) * CFrame.Angles(0.6 + math.sin(tt * 6 + i) * 0.2, i, 0.4)
				end
			end
			for i = 1, 2 do
				local h = helpers[i]
				local hop = math.abs(math.sin(tt * 16 + i)) * 0.3
				local cf = S.face(h.pos + UP * (0.45 + hop), h.look)
				h.body.CFrame = cf
				h.head.CFrame = cf * CFrame.new(0, 0.1, -0.85)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "FOGLIE IN ARRIVO!", cL, 0.7)
		S.warn(P, 3.5, 0.7, c)
		for i = 1, NL do
			G.after(0.05 * i, function()
				local lf = leaves[i]
				if not lf.p.Parent then
					return
				end
				S.fly(lf.p, me.pos + UP * 2, P + lf.off, 0.5, 3, function()
					lf.stuck = true
				end)
			end, "tagliafoglie foglia")
		end
		local function snipAt(word, dmg, from)
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = word, c = VEIN, size = 0.9 })
			S.hit(me, P, 3.5, dmg * k, { knock = 2, stun = 0.25, fx = item.fx, bag = rec })
			for i = from, from + 1 do
				if leaves[i] then
					leaves[i].stuck = false
					S.fade(leaves[i].p, 0.2)
				end
			end
		end
		S.seq({
			{ 0.7, function()
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 6, { tx = "TAC! TAC!", c = cL, size = 0.8 })
					S.hit(me, P, 3.5, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				end
				-- le formichine corrono dal "cespuglio"
				for i = 1, 2 do
					local h = helpers[i]
					local s = (i == 1) and -1 or 1
					local side = Vector3.new(-fd.Z, 0, fd.X) * s
					local from = me.pos
					S.anim(0.45, function(a)
						h.pos = from:Lerp(tp - fd * 1.6 + side * 1.5, a)
						h.look = G.flatDir(h.pos, tp)
					end)
				end
			end },
			{ 1.0, function()
				S.say(helpers[1].body, "...UNA PIANTA?", cA, 0.6)
				P = tp
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.6, function()
				snipAt("ZAC!", 2.5, 1)
				P = tp
				S.warn(P, 3.5, 0.55, c)
			end },
			{ 2.15, function()
				snipAt("ZAC!", 2.5, 3)
				P = tp
				S.say(helpers[2].body, "NON E' UNA FOGLIA!", cA, 0.7)
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.75, function()
				for i = 5, NL do
					leaves[i].stuck = false
					S.fade(leaves[i].p, 0.2)
				end
				if me.alive and S.alive(rec) then
					S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = VEIN, n = 8 })
					S.show("label", P + UP * 7, { tx = "VIA DI QUA!", c = cL, size = 1.3 })
					S.hit(me, P, 4.5, 8 * k, { knock = 28, up = 12, fx = item.fx, bag = rec })
				end
				for i = 1, 2 do
					S.fade(helpers[i].body, 0.3)
					S.fade(helpers[i].head, 0.3)
				end
				rec.leafBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 32,
				pause = 1.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return snip(me, t, rec)
				end,
			}
		end,
	}
end
