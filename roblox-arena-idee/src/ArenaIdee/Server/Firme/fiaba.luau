-- FIABA (stella K, summon): il draghetto che sputa fuoco esce dal libro come sempre. Ogni tanto pero'
-- RACCONTA: "C'ERA UNA VOLTA...", e dietro al nemico si apre in piedi un grande libro di fiabe come un
-- teatrino (il cerchio e' l'avviso). Pagina "GIORNO": sorge un sole di carta che scotta. Pagina "NOTTE":
-- il sole diventa luna e il nemico si addormenta. Pagina "TEMPORALE": arriva la nuvola e giu' un fulmine
-- che lo sveglia di colpo. Il libro si richiude piano: "...FINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COVER = Color3.fromRGB(60, 140, 80)
	local PAGE = Color3.fromRGB(250, 240, 215)
	local SUN = Color3.fromRGB(255, 200, 50)
	local MOON = Color3.fromRGB(215, 225, 255)
	local CLOUD = Color3.fromRGB(120, 125, 140)

	local function tell(me, t, rec)
		if me.fiaba or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.fiaba = true
		S.hold(me, 3)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or COVER
		local c = G.fxColor(item.fx, SUN)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local B = P + d * 3.5
		local base = CFrame.lookAt(B, B - d) -- il libro guarda il draghetto
		local L = 3.3
		local left = S.part({ size = Vector3.new(4, 5, 0.3), color = PAGE, mat = "Fabric", life = L })
		local right = S.part({ size = Vector3.new(4, 5, 0.3), color = PAGE, mat = "Fabric", life = L })
		local back = S.part({ size = Vector3.new(8.4, 5.4, 0.2), color = cC, life = L, transp = 1 })
		local orb = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = SUN, neon = true, transp = 1, life = L })
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = CLOUD, transp = 1, life = L })
		end
		local st = { open = 0, orbY = 1, cloud = -1, follow = false }
		S.loop(function()
			if not left.Parent then
				return false
			end
			-- la nuvola insegue il nemico finche' non compare il cerchio
			if st.follow and t.alive then
				P = S.ground(G.pos(t))
			end
			local a = (1 - st.open) * 1.45
			left.CFrame = base * CFrame.Angles(0, -a, 0) * CFrame.new(-2.05, 2.6, 0)
			right.CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(2.05, 2.6, 0)
			back.CFrame = base * CFrame.new(0, 2.7, 0.3)
			orb.CFrame = base * CFrame.new(0, 5 + st.orbY * 3, 0.6)
			for i = 1, 3 do
				local cx = st.cloud * 9 + (i - 2) * 1.8
				puffs[i].CFrame = CFrame.new(P + UP * (8.5 + (i % 2) * 0.5) + Vector3.new(-d.Z, 0, d.X) * cx)
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "C'ERA UNA VOLTA...", cC, 0.9)
		S.pose(me.model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
		S.anim(0.4, function(a)
			st.open = S.ease.out(a)
		end, function()
			back.Transparency = 0
		end)
		S.warn(P, 4, 1, c)
		local function alive()
			return S.alive(rec) and me.alive and me.model and me.model.Parent
		end
		-- a ogni pagina la mira si rifissa dove sta il nemico (e il cerchio lo dice prima)
		local function lock()
			if t.alive then
				P = S.ground(G.pos(t))
			end
		end
		S.seq({
			{ 0.35, function()
				S.show("label", B + UP * 7, { tx = "GIORNO", c = SUN, size = 0.9 })
				orb.Transparency = 0
				S.anim(0.5, function(a)
					st.orbY = 1 - a
				end)
			end },
			{ 0.7, function()
				if not alive() then
					return
				end
				S.show("ring", P, { c = SUN, r = 4 })
				S.hit(me, P, 4, 3 * k, { knock = 4, fx = item.fx, bag = rec })
				lock()
				S.warn(P, 3.5, 0.9, MOON)
			end },
			{ 1.25, function()
				S.show("label", B + UP * 7, { tx = "NOTTE", c = MOON, size = 0.9 })
				orb.Color = MOON
				orb.Size = Vector3.new(1.8, 1.8, 1.8)
				S.anim(0.3, function(a)
					st.orbY = a
				end)
			end },
			{ 1.6, function()
				if not alive() then
					return
				end
				local list = S.targets(me.team, P, 3.5)
				for i = 1, #list do
					S.status(list[i].u, "sleep", 0.9, 1, me)
				end
				S.show("glyphs", P + UP * 3, { tx = "z", c = MOON, n = 4, mode = "rise" })
				st.follow = true
				for i = 1, 3 do
					puffs[i].Transparency = 0
				end
				S.anim(0.45, function(a)
					st.cloud = -1 + S.ease.out(a)
				end)
			end },
			{ 1.85, function()
				st.follow = false
				lock()
				S.warn(P, 4, 0.6, CLOUD)
				S.show("label", B + UP * 8, { tx = "TEMPORALE!", c = CLOUD, size = 1 })
			end },
			{ 2.4, function()
				if not alive() then
					return
				end
				S.fx("bolt", { big = true, c = Color3.fromRGB(255, 250, 160), from = P + UP * 8, to = P })
				S.show("flash", P, { c = Color3.fromRGB(255, 250, 200), r = 5 })
				S.hit(me, P, 4, 7 * k, { knock = 10, up = 16, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.65, function()
				S.say(B + UP * 6, "...FINE!", cC, 0.8)
				S.anim(0.4, function(a)
					st.open = 1 - a
				end)
				for i = 1, 3 do
					S.fade(puffs[i], 0.3)
				end
				S.fade(orb, 0.3)
				back.Transparency = 1
			end },
			{ 3.1, function()
				S.fade(left, 0.2)
				S.fade(right, 0.2)
				if me.model and me.model.Parent then
					S.pose(me.model, "Head", CFrame.new(), 0.3)
				end
				me.fiaba = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 34,
				pause = 2.8,
				next = G.now() + 1,
				fn = function(me, t)
					return tell(me, t, rec)
				end,
			}
		end,
	}
end
