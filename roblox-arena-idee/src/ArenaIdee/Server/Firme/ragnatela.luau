-- TELA DI RAGNO (stella H, trappola): le tele appiccicose si posano come sempre. In piu', sotto i piedi del
-- nemico piu' vicino si disegna da sola una ragnatela bianca, filo dopo filo ("TSK TSK TSK..."). Quando e'
-- finita i bordi si alzano di scatto e la tela si chiude come un sacchetto: il nemico resta incollato e
-- tirato su ("PRESO AL VOLO!"). Poi il sacchetto lo lascia cadere a terra: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(245, 245, 250)

	local function seg(p, a, b, w)
		if p.Parent then
			p.Size = Vector3.new(w, w, math.max(0.1, (b - a).Magnitude))
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = item.colors[1] or SILK
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			local N = 6
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 12))
				S.warn(P, R, 1.1, Color3.fromRGB(200, 200, 255))
				S.say(P + UP * 4, "TSK TSK TSK...", c, 1)
				local spokes, rims = {}, {}
				for i = 1, N do
					spokes[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, transp = 0.1, life = 3 })
					rims[i] = S.part({ size = Vector3.new(0.1, 0.1, 1), color = c, neon = true, transp = 0.25, life = 3 })
				end
				-- lift: 0 = tela piatta, 1 = sacchetto chiuso in aria
				local function draw(grow, lift)
					local centre = P + UP * (0.1 + 5 * lift)
					local mids = {}
					for i = 1, N do
						local a = i / N * math.pi * 2
						local v = Vector3.new(math.cos(a), 0, math.sin(a))
						local outer = P + v * (R * grow * (1 - 0.75 * lift)) + UP * (0.1 + 7 * lift)
						seg(spokes[i], centre, outer, 0.12)
						mids[i] = centre:Lerp(outer, 0.6)
					end
					for i = 1, N do
						local j = (i % N) + 1
						if grow >= 0.6 then
							seg(rims[i], mids[i], mids[j], 0.1)
						else
							seg(rims[i], mids[i], mids[i], 0.1)
						end
					end
				end
				S.anim(1, function(a)
					draw(math.min(1, a * 1.4), 0)
				end)
				-- il sacchetto si chiude
				G.after(1.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local list = S.targets(u.team, P, R)
					S.show("label", P + UP * 6, { tx = "PRESO AL VOLO!", c = c, size = 1 })
					S.hit(u, P, R, 8 * k, { knock = 0, up = 30, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.6, 1, u)
					end
					S.anim(0.3, function(a)
						draw(1, S.ease.out(a))
					end)
				end, "ragnatela")
				-- lo lascia cadere
				G.after(1.75, function()
					if S.alive(rec) then
						S.warn(P, R, 0.8, c)
					end
				end, "ragnatela")
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.25, function(a)
						draw(1, 1 - a)
					end, function()
						S.fx("thud", { pos = P, r = R })
						S.show("label", P + UP * 4, { tx = "PLOF!", c = c, size = 0.9 })
						S.hit(u, P, R, 4 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
						for i = 1, N do
							S.fade(spokes[i], 0.5)
							S.fade(rims[i], 0.5)
						end
					end)
				end, "ragnatela")
			end, "ragnatela")
		end,
	}
end
