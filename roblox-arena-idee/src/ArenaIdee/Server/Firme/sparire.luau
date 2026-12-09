-- SPARIRE (stella F, potere): "POF!" sparisci come sempre, ma al tuo posto restano tre nuvolette lilla
-- con gli occhietti che volano dal nemico piu' vicino e gli girano attorno come nel gioco dei bicchieri
-- ("DOV'E'? DOV'E'?"). Un cerchio lilla si accende sotto di lui (l'avviso), poi le nuvolette gli
-- piombano addosso tutte insieme: "BU!", e lui resta confuso a guardarsi intorno. Tu intanto sei lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 160, 255)
	local GREY = Color3.fromRGB(225, 225, 235)

	return {
		route = "power",
		onUse = function(ps, item)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local bag = { item = item }
			local c = (item.colors or {})[2] or LILAC
			local c0 = (item.colors or {})[1] or GREY
			local home = G.pos(u)
			S.fx("poof", { pos = home, r = 4, c = c })
			S.show("label", home + UP * 3, { tx = "POF!", c = c })
			local e = S.enemy(u, 36)
			local puffs = {}
			for i = 1, 3 do
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = (i == 2) and c or c0, transp = 0.25, life = 3 })
				local eye = S.part({ size = Vector3.new(1.2, 0.35, 0.2), color = Color3.fromRGB(30, 20, 40), life = 3 })
				puffs[i] = { b = ball, eye = eye }
			end
			local center = e and G.pos(e) or home
			local at = nil -- punto bloccato quando appare l'avviso
			local t0 = G.now()
			S.loop(function()
				local t = G.now() - t0
				if t > 2.2 or not puffs[1].b.Parent then
					return false
				end
				if not at and e and e.alive then
					center = G.pos(e)
				end
				local goal = at or center
				for i = 1, 3 do
					local p = puffs[i]
					local ang = i * 2.09 + t * 5
					local r = 4.5
					if t > 1.4 then
						r = 4.5 * math.max(0, 1 - (t - 1.4) / 0.15)
					end
					local ring = goal + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * (1.5 + math.sin(t * 7 + i) * 0.4)
					local fly = math.clamp(t / 0.4, 0, 1)
					local pos = home:Lerp(ring, fly)
					p.b.CFrame = CFrame.new(pos)
					p.eye.CFrame = CFrame.lookAt(pos, goal) * CFrame.new(0, 0.3, -1.3)
				end
				return true
			end, 2.3)
			if not e then
				G.after(1.6, function()
					for i = 1, 3 do
						S.fade(puffs[i].b, 0.3)
						S.fade(puffs[i].eye, 0.3)
					end
				end, "sparire fine")
				return
			end
			S.say(center + UP * 4, "DOV'E'? DOV'E'?", c, 0.9)
			S.seq({
				{ 0.85, function()
					at = S.ground(e.alive and G.pos(e) or center)
					S.warn(at, 4, 0.7, c)
				end },
				{ 1.55, function()
					if not (u.alive and at) then
						return
					end
					S.show("label", at + UP * 4, { tx = "BU!", c = c, size = 1.4 })
					S.fx("poof", { pos = at + UP * 1.5, r = 4, c = c })
					local _, list = S.hit(u, at, 4, 8 * k, { knock = 12, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						local t = list[i].u
						S.status(t, "confuse", 1.4, 1, u)
						S.show("glyphs", t, { tx = "?", c = c, n = 4, mode = "spin", dur = 1.2 })
					end
					for i = 1, 3 do
						S.remove(puffs[i].b)
						S.remove(puffs[i].eye)
					end
				end },
			})
		end,
	}
end
