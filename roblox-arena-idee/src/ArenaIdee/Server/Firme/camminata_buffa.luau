-- CAMMINATA BUFFA (stella M, move): l'avanzata a passetti buffi che confonde resta. In piu' dal cielo
-- piovono due ZAMPONE DA PAPERA arancioni giganti e si infilano ai piedi del nemico: "PLOF!" (il cerchio e'
-- l'avviso). Adesso tocca a lui ballare il ballo del qua-qua: le zampone si alzano alte e sbattono per terra
-- a turno, "FLAP!", "FLOP!", facendolo saltellare. Poi si incrociano: "INCIAMPO!", e lui finisce a terra
-- a vedere le stelline, mentre le zampone se ne vanno: "QUA QUA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local YELLOW = Color3.fromRGB(255, 220, 60)

	local function waddle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[2] or ORANGE
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local feet = {}
		for i = 1, 2 do
			feet[i] = {
				s = (i == 1) and 1 or -1, lift = 0, cross = 0,
				sole = S.part({ size = Vector3.new(1.4, 0.35, 2.2), color = cO, life = L }),
				web = S.part({ shape = "Wedge", size = Vector3.new(2.6, 0.35, 1.6), color = cO, life = L }),
			}
		end
		local st = { drop = 14, pos = P, tgt = nil }
		S.loop(function(dt, t)
			if not (feet[1].sole.Parent and u.alive) then
				return false
			end
			if st.tgt and st.tgt.alive then
				st.pos = S.ground(G.pos(st.tgt))
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 2 do
				local f = feet[i]
				local x = f.s * (1.1 - f.cross * 1.6)
				local cf = S.face(st.pos + side * x + UP * (0.2 + st.drop + f.lift * 2.5), -d) * CFrame.Angles(-f.lift * 0.7, f.s * f.cross * 0.6, 0)
				f.sole.CFrame = cf
				f.web.CFrame = cf * CFrame.new(0, 0, -1.8) * CFrame.Angles(0, math.pi, 0)
			end
			return true
		end, L)
		S.say(u.model, "QUA QUA, SI BALLA!", cY, 0.8)
		S.warn(P, 3.5, 0.65, c)
		S.anim(0.6, function(a)
			st.drop = 14 * (1 - a * a)
		end)
		local function flap(i, at, word)
			G.after(at - 0.5, function()
				S.anim(0.5, function(a)
					feet[i].lift = S.ease.out(a)
				end)
				if st.tgt and st.tgt.alive then
					S.warn(st.pos, 3, 0.5, c)
				end
			end, "zampone alza")
			G.after(at, function()
				S.anim(0.1, function(a)
					feet[i].lift = 1 - a
				end)
				local t = st.tgt
				if not (u.alive and t and t.alive) then
					return
				end
				S.show("label", st.pos + UP * 5, { tx = word, c = cO, size = 0.9 })
				S.fx("thud", { pos = st.pos, r = 2 })
				S.hitOne(u, t, 2 * k, { knock = 0, up = 6, fx = item.fx, bag = bag })
			end, "zampone sbatte")
		end
		S.seq({
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOF!", c = cO, size = 1.1 })
				local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 2.2, 1, u)
					S.status(list[n].u, "slow", 2.2, 1, u)
				end
				st.tgt = list and list[1] and list[1].u or nil
				if st.tgt then
					S.say(st.tgt.model or P, "MA CHE PIEDI!?", cY, 0.8)
				end
			end },
			{ 2.0, function()
				-- le zampone si fermano qui: il cerchio non si sposta piu'
				st.tgt = nil
				S.warn(st.pos, 3.5, 0.6, c)
				S.anim(0.5, function(a)
					for i = 1, 2 do
						feet[i].cross = a
					end
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", st.pos + UP * 6, { tx = "INCIAMPO!", c = cY, size = 1.3 })
				S.show("glyphs", st.pos + UP * 4, { tx = "★", c = cY, n = 5, mode = "spin" })
				S.shake(st.pos, 0.5)
				S.hit(u, st.pos, 3.5, 7 * k, { knock = 6, up = 12, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.say(st.pos + UP * 3, "QUA QUA!", cO, 0.5)
				S.anim(0.4, function(a)
					st.drop = 12 * a * a
				end, function()
					for i = 1, 2 do
						S.remove(feet[i].sole)
						S.remove(feet[i].web)
					end
				end)
			end },
		})
		flap(1, 1.3, "FLAP!")
		flap(2, 1.8, "FLOP!")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- aspetta la fine dei passetti buffi
			G.after(0.5, function()
				waddle(ps, item)
			end, "camminata buffa")
		end,
	}
end
