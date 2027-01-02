-- SEQUOIA (stella H, sradica): sotto il nemico la terra si gonfia (cerchio verde) e "MILLE ANNI... SVEGLIA!":
-- una sequoia gigantesca spunta di colpo e se lo porta in alto sulla chioma. Poi l'albero conta i suoi anni:
-- dal tronco partono a terra tre anelli di legno che si allargano uno dopo l'altro ("100!", "500!",
-- "1000!") e spingono via chi incontrano. Alla fine la sequoia sbadiglia e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 120, 50)
	local BARK = Color3.fromRGB(150, 80, 50)
	local H = 30
	local R = 15

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local leaf = item.colors[1] or LEAF
		local bark = G.fxColor(item.fx, item.colors[2] or BARK)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
		S.warn(P, 5, 0.9, leaf)
		S.fx("uproot", { pos = P, r = 5 })
		S.say(u.model, "MILLE ANNI... SVEGLIA!", leaf, 1)
		local tree = S.prop("tree", "giant", { leaf, bark }, H)
		S.place(tree, CFrame.new(P - UP * (H + 2)))
		S.remove(tree, 6)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and tree.Parent) then
					return
				end
				S.anim(0.5, function(a)
					if tree.Parent then
						S.place(tree, CFrame.new(P - UP * (H + 2) * (1 - S.ease.out(a))) * CFrame.Angles(0, a * 0.8, 0))
					end
				end)
				S.shake(P, 1.5)
				S.show("label", P + UP * 8, { tx = "SU SU SU!", c = leaf, size = 1.2 })
				S.hit(u, P, 5, 10 * k, { knock = 6, up = 70, fx = item.fx, bag = rec })
			end },
			{ 1.5, function()
				if S.alive(rec) then
					S.warn(P, R, 0.9, bark)
					S.say(P + UP * (H * 0.6), "CONTIAMO GLI ANNI!", bark, 0.9)
				end
			end },
		})
		-- tre anelli dell'eta' che si allargano a terra
		local labels = { "100!", "500!", "1000!" }
		for i = 1, 3 do
			G.after(2.4 + (i - 1) * 0.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("ring", P + UP * 0.3, { c = bark, r = R, dur = 0.55 })
				S.show("label", P + UP * (6 + i), { tx = labels[i], c = bark, size = 0.8 + i * 0.2 })
				local seen = {}
				S.anim(0.55, function(a)
					local r = 2 + (R - 2) * a
					local list = S.targets(u.team, P, r)
					for j = 1, #list do
						local t = list[j].u
						local dd = Vector3.new(G.pos(t).X - P.X, 0, G.pos(t).Z - P.Z).Magnitude
						if not seen[t] and dd > r - 4 then
							seen[t] = true
							S.hitOne(u, t, 5 * k, { knock = 20 + i * 8, up = 10, fx = item.fx, bag = rec })
						end
					end
				end)
			end, "anelli")
		end
		G.after(4.6, function()
			if not tree.Parent then
				return
			end
			S.say(P + UP * (H * 0.6), "UAAAH... BUONANOTTE", leaf, 0.8)
			S.anim(0.9, function(a)
				if tree.Parent then
					S.place(tree, CFrame.new(P - UP * (H + 2) * S.ease.inOut(a)) * CFrame.Angles(0, 0.8, 0))
				end
			end, function()
				S.remove(tree)
			end)
			S.fx("uproot", { pos = P, r = 5 })
		end, "sequoia")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.25, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
