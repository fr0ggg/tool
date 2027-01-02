-- NUVOLETTA VIVENTE (stella J, summon): la nuvoletta ti segue e spara gocce di pioggia come sempre. Ogni
-- tanto pero' gioca a "CHE FORMA HA?": sette sbuffi bianchi escono da lei e sopra il nemico si mettono in
-- fila a formare un MARTELLO di nuvola, "GUARDA... SEMBRA UN MARTELLO!" (il cerchio e' l'avviso). Il
-- martello si carica all'indietro e cala giu': "BONK!". Poi gli sbuffi tornano a casa: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 252, 255)
	-- posti degli sbuffi nel martello (manico lungo l'asse Y, testa in cima di traverso)
	local SLOTS = {
		{ Vector3.new(0, 1.2, 0), 1.6 },
		{ Vector3.new(0, 2.6, 0), 1.6 },
		{ Vector3.new(0, 4.0, 0), 1.6 },
		{ Vector3.new(0, 5.4, 0), 1.6 },
		{ Vector3.new(-1.9, 7.0, 0), 2.6 },
		{ Vector3.new(0, 7.0, 0), 3 },
		{ Vector3.new(1.9, 7.0, 0), 2.6 },
	}

	local function hammer(me, t, rec)
		if me.forma or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.forma = true
		S.hold(me, 2.6)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 190, 255))
		local puffC = item.colors[1] or WHITE
		local P = S.ground(G.pos(t))
		local home = S.cf(me.model).Position
		local d = G.flatDir(home, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local pivot = P - d * 7 + UP * 1.5
		local st = { form = 0, th = 0, back = 0 }
		local puffs = {}
		for i = 1, #SLOTS do
			local s = SLOTS[i][2]
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = puffC, transp = 0.1, life = 2.6, cf = CFrame.new(home) })
		end
		local function slot(i)
			local F = CFrame.lookAt(pivot, pivot + d) * CFrame.Angles(-st.th, 0, 0)
			return (F * CFrame.new(SLOTS[i][1])).Position
		end
		S.loop(function(dt, tt)
			if not puffs[1].Parent then
				return false
			end
			local src = (me.model and me.model.Parent) and S.cf(me.model).Position or home
			for i = 1, #puffs do
				local q = slot(i)
				local p = src:Lerp(q, st.form) + UP * (math.sin(tt * 4 + i) * 0.15)
				if st.back > 0 then
					p = q:Lerp(src, st.back)
				end
				puffs[i].CFrame = CFrame.new(p)
			end
			return S.alive(rec)
		end, 2.6)
		S.say(me.model, "GUARDA... SEMBRA UN MARTELLO!", c, 1)
		S.warn(P, 3.5, 1.1, c)
		S.anim(0.5, function(a)
			st.form = S.ease.out(a)
		end)
		S.seq({
			-- si carica all'indietro
			{ 0.55, function()
				S.anim(0.45, function(a)
					st.th = -0.5 * S.ease.out(a)
				end)
			end },
			-- e cala giu'
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.th = -0.5 + (math.pi / 2 + 0.5) * a * a
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "BONK!", c = c, size = 1.4 })
					S.show("ring", P + UP * 0.3, { c = puffC, r = 3.5, dur = 0.4 })
					S.shake(P, 0.8)
					S.hit(me, P, 3.5, 8 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec })
				end)
			end },
			-- gli sbuffi tornano alla nuvoletta
			{ 1.6, function()
				S.say(me.model, "PUFF!", puffC, 0.5)
				S.anim(0.5, function(a)
					st.back = math.max(0.01, a)
					for i = 1, #puffs do
						local s = SLOTS[i][2] * (1 - 0.7 * a)
						if puffs[i].Parent then
							puffs[i].Size = Vector3.new(s, s * 0.8, s)
						end
					end
				end, function()
					for i = 1, #puffs do
						S.remove(puffs[i])
					end
				end)
			end },
			{ 2.3, function()
				me.forma = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.nuvN = (rec.nuvN or 0) + 1
			u.special = {
				every = 7,
				range = 32,
				pause = 2.4,
				next = G.now() + 0.5 + (rec.nuvN - 1) * 3,
				fn = function(me, t)
					return hammer(me, t, rec)
				end,
			}
		end,
	}
end
