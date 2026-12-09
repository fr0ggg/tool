-- VIDEO VIRALE (stella G, aura): tutti si fermano a guardare il tuo video come sempre. In piu' sopra il
-- nemico piu' vicino si accende un telefono gigante col contatore delle visualizzazioni che impazzisce:
-- "10... 1.000... 100.000..." e a ogni salto il cerchio rosa sotto di lui si allarga. A "1 MILIONE!" il
-- telefono vibra e gli piove addosso una valanga di notifiche a cuore che lo lasciano cotto d'amore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 170)
	local DARK = Color3.fromRGB(25, 25, 30)
	local STEPS = { "10", "1.000", "100.000" }

	local function viral(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or DARK
		local c2 = G.fxColor(item.fx, item.colors[2] or PINK)
		S.say(u.model, "GUARDATE QUA!", c2, 0.7)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local face = G.flatDir(P, G.pos(u))
			local top = P + UP * 9
			local body = S.part({ size = Vector3.new(4.2, 7, 0.5), color = c1, mat = "SmoothPlastic", life = 3.4, cf = CFrame.lookAt(top, top + face) })
			local scr = S.part({ size = Vector3.new(3.6, 6, 0.1), color = c2, neon = true, transp = 0.3, life = 3.4 })
			local buzz = 0
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local h = top + UP * math.sin(t * 3) * 0.3 + Vector3.new(math.sin(t * 70) * buzz, 0, 0)
				body.CFrame = CFrame.lookAt(h, h + face)
				scr.CFrame = body.CFrame * CFrame.new(0, 0, -0.3)
				return t < 3.3
			end, 3.4)
			for i = 1, #STEPS do
				G.after((i - 1) * 0.35, function()
					if not body.Parent then
						return
					end
					S.show("label", top + UP * 4.5, { tx = STEPS[i], c = Color3.new(1, 1, 1), size = 0.6 + i * 0.15 })
					S.fx("pulse", { c = c2, pos = P, r = 1.5 + i })
					S.warn(P, 2.4 + i * 0.7, 1.4 - (i - 1) * 0.35, c2)
				end, "virale")
			end
			G.after(1.05, function()
				buzz = 0.25
				S.show("label", top + UP * 5, { tx = "1 MILIONE!", c = c2, size = 1.3 })
				S.show("confetti", top, { c = c2, c2 = Color3.new(1, 1, 1), n = 12 })
			end, "virale")
			-- la valanga di notifiche a cuore
			G.after(1.1, function()
				for i = 1, 6 do
					local off = Vector3.new(math.cos(i * 1.05), 0, math.sin(i * 1.05)) * (0.5 + (i % 3))
					local n = S.part({ size = Vector3.new(1.4, 1.4, 0.3), color = (i % 2 == 0) and c2 or Color3.new(1, 1, 1), neon = true, life = 1.2, pos = top })
					S.fly(n, top + off * 0.3, P + off + UP * 0.4, 0.3 + i * 0.03, 1, function()
						S.fade(n, 0.3)
					end, 1)
				end
			end, "virale")
			G.after(1.4, function()
				S.fade(body, 0.4)
				S.fade(scr, 0.4)
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 3, { tx = "<3", c = c2, n = 8 })
				local _, list = S.hit(u, P, 4.5, 12 * k, { knock = 20, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "charm", 1.5, 1, u)
					S.show("label", list[i].u, { tx = "+1 FAN", c = c2, size = 0.7 })
				end
			end, "virale")
		end, "virale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			viral(ps, item)
		end,
	}
end
