-- DENTI DELLA TERRA (stella M, trap): le tre trappole di punte restano nascoste come sempre. In piu' attorno
-- al nemico la terra apre la BOCCA: un cerchio di denti di pietra spunta dal suolo (l'anello e' l'avviso)
-- e "GNAM!" si chiude su di lui. La terra mastica, "CRUNCH... CRUNCH...", poi fa una smorfia: "BLEAH! SA
-- DI CALZINI!". Una lingua rosa sale da sotto e lo sputa in aria: "PTUI!". E un dente salta via: "OPS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOOTH = Color3.fromRGB(230, 225, 205)
	local GUM = Color3.fromRGB(110, 85, 65)
	local TONGUE = Color3.fromRGB(240, 120, 140)
	local N = 8
	local R = 4

	local function mouth(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[2] or GUM
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(200, 150, 90))
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or spot)
		local L = 3.5
		local teeth = {}
		for i = 1, N do
			teeth[i] = S.part({ size = Vector3.new(1.5, 3.6, 1.2), color = TOOTH, mat = "Slate", life = L })
		end
		local gum = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 + 3, R * 2 + 3), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = cG, mat = "Ground", life = L })
		local tongue = S.part({ shape = "Ball", size = Vector3.new(4, 1.2, 4), cf = CFrame.new(P - UP * 2), color = TONGUE, life = L })
		local st = { rise = 0, tilt = 0.45, chew = 0 }
		S.loop(function()
			if not gum.Parent then
				return false
			end
			for i = 1, N do
				local tp = teeth[i]
				if tp.Parent then
					local a = (i / N) * math.pi * 2
					local rd = Vector3.new(math.cos(a), 0, math.sin(a))
					local ax = UP:Cross(rd)
					local base = P + rd * R + UP * (st.chew - 3.6 * (1 - st.rise))
					tp.CFrame = CFrame.new(base) * CFrame.fromAxisAngle(ax, st.tilt) * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, a, 0)
				end
			end
			return S.alive(rec)
		end, L)
		S.fx("uproot", { pos = P, r = R })
		S.warn(P, R + 0.5, 0.7, c)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.tilt = 0.45 - 1.05 * a
				end)
				S.show("label", P + UP * 6, { tx = "GNAM!", c = TOOTH, size = 1.4 })
				S.shake(P, 0.4)
				S.hit(u, P, R + 0.5, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
				S.warn(P, R, 1.1, c)
			end },
			{ 0.95, function()
				for i = 1, 2 do
					G.after((i - 1) * 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.35, function(a)
							st.chew = math.sin(a * math.pi) * 1.2
						end)
						S.show("label", P + UP * (5 + i), { tx = "CRUNCH...", c = cG, size = 0.8 })
						S.hit(u, P, R, 2 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					end, "denti della terra crunch")
				end
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(P + UP * 7, "BLEAH! SA DI CALZINI!", TONGUE, 0.8)
				S.show("glyphs", P + UP * 4, { tx = "~", c = Color3.fromRGB(150, 200, 90), n = 5 })
				S.warn(P, 3, 0.6, TONGUE)
				S.anim(0.2, function(a)
					st.tilt = -0.6 + 0.9 * a
				end)
			end },
			{ 2.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.18, function(a)
					if tongue.Parent then
						tongue.CFrame = CFrame.new(P + UP * (-2 + 3.5 * a))
					end
				end)
				S.show("label", P + UP * 7, { tx = "PTUI!", c = TONGUE, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 2.5 })
				S.hit(u, P, 3, 6 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
				-- un dente salta via
				local loose = teeth[1]
				teeth[1] = S.part({ size = Vector3.new(0.1, 0.1, 0.1), transp = 1, life = 0.1 })
				if loose.Parent then
					local away = S.ground(P + Vector3.new(R + 5, 0, 1))
					S.fly(loose, loose.Position, away + UP * 1, 0.6, 6, nil, 2)
					S.say(away + UP * 3, "OPS!", TOOTH, 0.6)
				end
			end },
			{ 2.8, function()
				S.anim(0.5, function(a)
					st.rise = 1 - a
				end)
				S.fade(tongue, 0.4)
				S.fade(gum, 0.6)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			S.base(u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive then
					mouth(rec, u, spot)
				end
			end, "denti della terra")
		end,
	}
end
