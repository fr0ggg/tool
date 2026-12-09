-- MANICA A VENTO (stella P, melee): ogni sventolata solleva i nemici, come sempre. Al primo colpo e poi ogni
-- quattro la manica si gonfia e le sue cinque STRISCE bianche e arancioni si sfilano una dopo l'altra, "UNO,
-- DUE... CINQUE NODI!", e volano come anelli attorno al nemico, impilandosi uno sull'altro: lui si ritrova
-- DENTRO una manica a vento in piedi (il cerchio e' l'avviso). "VENTO FORTE!": la raffica soffia su per il
-- tubo come in un camino e lo spara in aria, mentre gli anelli girano via nel cielo come trottole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local N = 5
	local WORDS = { "UNO", "DUE", "TRE", "QUATTRO", "CINQUE NODI!" }

	local function sock(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.manicaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 235, 255))
		local P = S.ground(G.pos(e))
		local L = 2.9
		local rings = {}
		-- slot[i] = 0 in mano, 1 al suo posto attorno al nemico; spin e up per il volo finale
		local st = { slot = {}, spin = 0, up = 0, sz = math.clamp(item.size or 1, 0.8, 1.4) }
		for i = 1, N do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 5, 5), color = (i % 2 == 1) and cO or cW, transp = 0.45, life = L })
			st.slot[i] = 0
		end
		S.loop(function(dt, t)
			if not rings[1].Parent then
				return false
			end
			local hand = u.root and (u.root.CFrame * CFrame.new(1.2, 2.5, -3)).Position or P
			for i = 1, N do
				local a = st.slot[i]
				local dia = (5.6 - i * 0.45) * st.sz
				local goal = P + UP * (0.5 + (i - 1) * 0.95 + st.up * (1 + i * 0.4))
				local pos = hand:Lerp(goal, a) + UP * (3 * 4 * a * (1 - a))
				local sc = 0.35 + 0.65 * a
				rings[i].Size = Vector3.new(0.8, dia * sc, dia * sc)
				rings[i].CFrame = CFrame.new(pos) * CFrame.Angles(0, st.spin * (1 + i * 0.3), math.pi / 2 + st.up * 0.3 * ((i % 2 == 0) and 1 or -1))
			end
			return u.alive
		end, L)
		S.say(u.model, "SI GONFIA...", cO, 0.6)
		S.warn(P, 3.5, 1.3, c)
		for i = 1, N do
			G.after(0.05 + i * 0.16, function()
				if not u.alive then
					return
				end
				S.anim(0.35, function(a)
					st.slot[i] = S.ease.out(a)
				end)
				S.show("label", P + UP * (5 + i * 0.5), { tx = WORDS[i], c = (i % 2 == 1) and cO or cW, size = i == N and 1.1 or 0.7 })
			end, "manica striscia")
		end
		G.after(1.35, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 9, { tx = "VENTO FORTE!", c = c, size = 1.4 })
			S.show("smoke", P + UP, { c = Color3.fromRGB(240, 248, 255), n = 6 })
			S.show("ring", P + UP * 0.5, { c = c, r = 5 })
			S.hit(u, P, 3.5, 8 * k, { knock = 4, up = 34, fx = item.fx, bag = bag })
			S.anim(0.8, function(a)
				st.spin = a * 14
				st.up = a * 8
			end)
			for i = 1, N do
				S.fade(rings[i], 0.8)
			end
		end, "manica raffica")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.manicaT or 0) then
				return
			end
			sock(ps, item, w)
		end,
	}
end
