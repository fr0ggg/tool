-- CARRELLO DELLE BIBITE (stella P, mount): sfrecci nel corridoio ammaccando ginocchia come sempre. Ogni
-- tanto pero' il carrello frena di colpo, "ACQUA, SUCCO O BIBITA?", e dal ripiano saltano su tre grossi
-- bicchieri di carta che si mettono in fila sopra il nemico (il cerchio e' l'avviso). Non aspettano la
-- risposta: si rovesciano uno dopo l'altro, "ACQUA!" (splash), "SUCCO!" (appiccica e rallenta) e
-- "BIBITA!", che frizza e lo stappa in aria tra le bollicine. Il carrello conclude: "SERVITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CUP = Color3.fromRGB(245, 245, 240)
	local DRINKS = {
		{ "ACQUA!", Color3.fromRGB(110, 190, 255) },
		{ "SUCCO!", Color3.fromRGB(255, 150, 30) },
		{ "BIBITA!", Color3.fromRGB(150, 90, 50) },
	}

	local function serve(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[2] or Color3.fromRGB(60, 110, 220)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
		S.hold(me, 2.9)
		local start = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		S.say(model, "ACQUA, SUCCO O BIBITA?", cB, 0.9)
		S.show("label", start + UP * 4, { tx = "SKRRT!", c = cB, size = 0.7 })
		S.warn(P, 3.6, 1.9, c)
		local cups, tops, tips, spots = {}, {}, {}, {}
		for i = 1, 3 do
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.5, 1.5), color = CUP, life = L })
			tops[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = DRINKS[i][2], life = L })
			tips[i] = 0
			spots[i] = start + UP * 3
		end
		S.loop(function()
			if not cups[1].Parent then
				return false
			end
			for i = 1, 3 do
				local cf = CFrame.lookAt(spots[i], spots[i] + d) * CFrame.Angles(math.rad(tips[i]), 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				cups[i].CFrame = cf
				tops[i].CFrame = cf * CFrame.new(0.8, 0, 0)
			end
			return true
		end, L)
		-- i bicchieri saltano in fila sopra il nemico
		for i = 1, 3 do
			local from = start + UP * 3
			local to = P + UP * 7 + side * (i - 2) * 2.2
			S.anim(0.5, function(a)
				spots[i] = from:Lerp(to, a) + UP * 5 * math.sin(a * math.pi)
			end)
		end
		local function pour(i, at)
			G.after(at, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.2, function(a)
					tips[i] = 150 * a
				end)
				local col = DRINKS[i][2]
				local stream = S.part({ size = Vector3.new(0.7, 6, 0.7), cf = CFrame.new(spots[i] - UP * 3.5), color = col, transp = 0.2, life = 0.5 })
				S.fade(stream, 0.4)
				S.show("label", P + UP * (6 + i * 0.6), { tx = DRINKS[i][1], c = col, size = (i == 3) and 1.2 or 0.8 })
				if i == 1 then
					S.show("smoke", P, { c = col, n = 4 })
					S.hit(me, P, 3.6, 3 * k, { knock = 8, fx = item.fx, bag = rec })
				elseif i == 2 then
					S.hit(me, P, 3.6, 3 * k, { knock = 2, slow = 1.6, fx = item.fx, bag = rec })
				else
					S.show("sparkle", P + UP * 2, { c = Color3.fromRGB(255, 255, 255), n = 12 })
					S.show("label", P + UP * 3, { tx = "FIZZ!", c = c, size = 0.9 })
					S.hit(me, P, 3.8, 6 * k, { knock = 6, up = 16, stun = 0.4, fx = item.fx, bag = rec })
				end
			end, "carrello versa")
		end
		pour(1, 1.0)
		pour(2, 1.5)
		pour(3, 2.0)
		G.after(2.4, function()
			if model.Parent then
				S.say(model, "SERVITO!", cB, 0.7)
			end
			for i = 1, 3 do
				S.fade(cups[i], 0.4)
				S.fade(tops[i], 0.4)
			end
		end, "carrello fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 26,
				pause = 2.9,
				next = G.now() + 0.4,
				fn = function(me, t)
					return serve(me, t, rec)
				end,
			}
		end,
	}
end
