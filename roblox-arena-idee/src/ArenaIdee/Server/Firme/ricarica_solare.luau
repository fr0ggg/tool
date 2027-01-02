-- RICARICA SOLARE (stella Q, buff): ti ricarichi di sole e torni come nuovo, come sempre. In piu' sopra la
-- tua testa si apre un SOFFIONE DELLA DOCCIA fatto di luce e ti fai una doccia di gocce di sole, cantando:
-- "LA LA LAAA!" (la barra del sole si riempie). Poi ti SCROLLI come un cagnolino bagnato: "SCROLLATA!", e
-- tre goccioloni di sole volano ad arco sul nemico (un cerchio dove cade ognuno): "SPLASH DI SOLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local CHROME = Color3.fromRGB(220, 225, 235)

	local function shower(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		-- il soffione: tubo piegato e disco coi buchini di luce
		local pipe = S.part({ size = Vector3.new(0.35, 0.35, 2.4), color = CHROME, mat = "Metal", life = 2.2 })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = cS, neon = true, life = 2.2 })
		local drops = {}
		for i = 1, 6 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.6, 0.35), color = cS, neon = true, life = 2.2 })
		end
		local st = { on = true }
		S.loop(function(dt, t)
			if not (head.Parent and u.alive) then
				return false
			end
			local H = G.pos(u) + UP * 6.5
			pipe.CFrame = CFrame.new(H + u.root.CFrame.LookVector * -1.2 + UP * 0.4) * (u.root.CFrame - u.root.Position)
			head.CFrame = CFrame.new(H) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 6 do
				local f = (t * 2.2 + i / 6) % 1
				local a = i * math.pi / 3
				drops[i].Transparency = st.on and 0 or 1
				drops[i].CFrame = CFrame.new(H + Vector3.new(math.cos(a) * 0.8, -f * 5.5, math.sin(a) * 0.8))
			end
			return true
		end, 2.2)
		S.show("spot", u.model, { c = cS, dur = 1.2 })
		S.show("meter", u.model, { tx = "SOLE", c = cS, dur = 1.1 })
		S.say(u.model, "LA LA LAAA!", cS, 0.9)
		S.seq({
			{ 1.1, function()
				st.on = false
				S.fade(head, 0.4)
				S.fade(pipe, 0.4)
				if not u.alive then
					return
				end
				S.say(u.model, "SCROLLATA!", cO, 0.6)
				S.show("props", G.pos(u) + UP * 2, { mode = "ball", c = cS, n = 12, size = 0.35 })
			end },
		})
		-- tre goccioloni: avviso, volo ad arco, splash
		for i = 1, 3 do
			G.after(1.1 + (i - 1) * 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
				local last = (i == 3)
				S.warn(P, last and 4 or 3, 0.7, c)
				G.after(0.2, function()
					if not u.alive then
						return
					end
					local from = G.pos(u) + UP * 2.5
					local blob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.5, 1.2) * (last and 1.4 or 1), color = cS, neon = true, life = 1, cf = CFrame.new(from) })
					S.fly(blob, from, P + UP * 0.6, 0.5, 6, function()
						S.remove(blob)
						if not u.alive then
							return
						end
						S.fx("pop", { c = cS, pos = P + UP, r = last and 4 or 3 })
						S.show("label", P + UP * (5 + i * 0.4), { tx = last and "SPLASH DI SOLE!" or "SPLASH!", c = last and cO or cS, size = last and 1.2 or 0.8 })
						S.hit(u, P, last and 4 or 3, (last and 7 or 4) * k, { knock = last and 24 or 6, up = last and 10 or 0, fx = item.fx, bag = bag })
					end)
				end, "solare goccia")
			end, "solare avviso")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shower(ps, item)
		end,
	}
end
