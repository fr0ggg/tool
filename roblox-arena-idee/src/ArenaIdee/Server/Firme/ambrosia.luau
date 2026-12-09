-- AMBROSIA (stella J, buff): il cibo degli dei ti rimette in forma, come sempre. Ma e' COSI' buono che
-- sopra la tua testa la coppa d'oro si rovescia, tu la scoli tutta ("SQUISITO!")... e ti viene il
-- SINGHIOZZO DIVINO. Prima di ogni "HIC!" si accende il grande cerchio dorato attorno a te, poi parte
-- un'onda d'oro che si allarga e scuote chi trova. Al terzo, "...HIIIC!", l'onda li fa volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local CREAM = Color3.fromRGB(255, 240, 200)
	local R = 16
	local WORDS = { "HIC!", "HIC!", "...HIIIC!" }

	local function hiccups(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local cC = item.colors[3] or CREAM
		-- la coppa d'oro sopra la testa si rovescia e versa
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4), color = c, mat = "Metal", life = 1.6 })
		local drink = S.part({ size = Vector3.new(0.35, 2.4, 0.35), color = cC, neon = true, transp = 1, life = 1.6 })
		S.anim(0.8, function(a)
			if not (u.alive and u.root and cup.Parent) then
				return
			end
			local tip = math.min(1, a * 2.5)
			local base = u.root.CFrame * CFrame.new(0, 4.6, -0.4)
			cup.CFrame = base * CFrame.Angles(0, 0, math.pi / 2 + tip * 2.2)
			drink.CFrame = u.root.CFrame * CFrame.new(0, 3.1, -0.4)
			drink.Transparency = (a > 0.35 and a < 0.85) and 0.2 or 1
		end, function()
			S.fade(cup, 0.3)
			S.remove(drink)
		end)
		S.say(u.model, "SQUISITO!", c, 0.9)
		for i = 1, 3 do
			local tw = 0.35 + (i - 1) * 0.65
			local C
			G.after(tw, function()
				if not (u.alive and u.root) then
					return
				end
				C = S.ground(G.pos(u))
				S.warn(C, R, 0.6, (i == 3) and c or cC)
			end, "ambrosia avviso")
			G.after(tw + 0.6, function()
				if not (u.alive and C) then
					return
				end
				S.say(u.model, WORDS[i], c, 0.6)
				S.show("bubble", u, { tx = WORDS[i], c = c })
				S.show("ring", C + UP, { c = c, r = R, n = (i == 3) and 3 or 1 })
				S.show("sparkle", u, { c = cC, n = 6 + i * 2 })
				local big = (i == 3)
				local seen = {}
				local dmg = (big and 8 or 4) * k
				-- l'onda si allarga: chi tocca prende il colpo una sola volta
				S.anim(0.35, function(a)
					if not u.alive then
						return
					end
					local r = 2 + (R - 2) * a
					local _, list = S.hit(u, C, r, dmg, { knock = big and 30 or 12, up = big and 18 or nil, fx = item.fx, bag = bag, skip = seen })
					for j = 1, #list do
						seen[list[j].u] = true
					end
				end)
			end, "ambrosia hic")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hiccups(ps, item)
		end,
	}
end
