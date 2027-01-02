-- FORBICINA (stella N, melee): le pinze sulla coda che fanno zac zac restano. Al primo colpo e poi ogni
-- quattro arriva una forbicina gigante che fa MARCIA INDIETRO come un camioncino, "BIP... BIP... BIP...",
-- con la coda puntata sul nemico e le pinze spalancate (il cerchio e' l'avviso). "ZAC!": lo pizzica, poi
-- alza la coda sopra la schiena come una gru e "OPLA'!" lo lancia via. Riparte tutta contenta: "BRUUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(120, 70, 35)
	local RED = Color3.fromRGB(140, 40, 30)
	local LEG = Color3.fromRGB(70, 45, 30)

	local function reverse(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.forbT = G.now() + 2.8
		local k = S.mul(item)
		local cB = item.colors[1] or BROWN
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local parts = {}
		local function add(spec)
			spec.life = L
			parts[#parts + 1] = S.part(spec)
			return parts[#parts]
		end
		local head = add({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cB })
		local thorax = add({ size = Vector3.new(1.6, 0.9, 1.6), color = cB })
		local abd = {}
		for i = 1, 3 do
			abd[i] = add({ shape = "Cylinder", size = Vector3.new(1.8 - i * 0.15, 1.1, 1.1), color = (i % 2 == 0) and cR or cB })
		end
		local pin = { add({ size = Vector3.new(0.35, 0.35, 2.6), color = cR }), add({ size = Vector3.new(0.35, 0.35, 2.6), color = cR }) }
		local legs = {}
		for i = 1, 6 do
			legs[i] = add({ size = Vector3.new(0.2, 0.2, 1.6), color = LEG })
		end
		-- la forbicina guarda lontano dal nemico: la coda (dietro, +z) punta su di lui
		local st = { pos = P + d * 9, open = 0.15, raise = 0 }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local base = S.face(st.pos + UP * 1.1, d)
			head.CFrame = base * CFrame.new(0, 0, -1.6)
			thorax.CFrame = base * CFrame.new(0, 0, -0.4)
			for i = 1, 3 do
				abd[i].CFrame = base * CFrame.new(0, 0, 0.5 + i * 0.9)
			end
			local piv = base * CFrame.new(0, 0, 3.2) * CFrame.Angles(-st.raise, 0, 0)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				pin[i].CFrame = piv * CFrame.Angles(0, s * st.open, 0) * CFrame.new(0, 0, 1.2)
			end
			for i = 1, 6 do
				local s = (i % 2 == 0) and 1 or -1
				local z = (math.floor((i - 1) / 2) - 1) * 0.6 - 0.4
				local sw = math.sin(t * 18 + i) * 0.4
				legs[i].CFrame = base * CFrame.new(s * 1.1, -0.5, z) * CFrame.Angles(0.6, s * (1.3 + sw), 0)
			end
			return true
		end, L)
		S.show("smoke", st.pos, { c = cB, n = 4, r = 2 })
		S.warn(P, 3.2, 1, c)
		local from = st.pos
		S.anim(0.9, function(a)
			st.pos = from:Lerp(P + d * 4.3, S.ease.out(a))
			st.open = 0.15 + 0.5 * a
		end)
		for i = 1, 3 do
			G.after(i * 0.28 - 0.2, function()
				if head.Parent then
					S.show("label", head.Position + UP * (2.5 + i * 0.4), { tx = "BIP...", c = Color3.fromRGB(255, 200, 60), size = 0.6 })
				end
			end, "forbicina bip")
		end
		G.after(1, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.open = 0.65 * (1 - a) + 0.05
			end)
			S.show("label", P + UP * 5, { tx = "ZAC!", c = c, size = 1.1 })
			S.hit(u, P, 3.2, 5 * k, { knock = 2, stun = 0.7, fx = item.fx, bag = w })
			S.warn(P, 3.5, 0.6, c)
		end, "forbicina zac")
		G.after(1.15, function()
			S.anim(0.5, function(a)
				st.raise = 2.2 * S.ease.inOut(a)
			end)
		end, "forbicina gru")
		G.after(1.65, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 7, "OPLA'!", cB, 0.6)
			S.hit(u, P - d * 2, 4, 6 * k, { knock = 24, up = 20, fx = item.fx, bag = w })
			S.anim(0.3, function(a)
				st.open = 0.05 + 0.6 * a
				st.raise = 2.2 * (1 - a)
			end)
		end, "forbicina lancio")
		G.after(2, function()
			if not head.Parent then
				return
			end
			S.say(head, "BRUUM!", cB, 0.5)
			local p0 = st.pos
			S.anim(0.6, function(a)
				st.pos = p0 + d * 8 * a * a
			end, function()
				for i = 1, #parts do
					S.fade(parts[i], 0.25)
				end
			end)
		end, "forbicina via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.forbT or 0) then
				return
			end
			reverse(ps, item, w)
		end,
	}
end
