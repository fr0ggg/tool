-- UOVO DIPINTO (stella G, lancio): lanci l'uovo come sempre, ma attorno al nemico spuntano dall'erba altre
-- tre uova dipinte nascoste, una per colore, che tremano ("CRIC... CRIC..."). Si schiudono una dopo l'altra
-- (ognuna col suo cerchio colorato) e ogni colore fa uno scherzo diverso: la prima lo incolla col tuorlo
-- ("APPICCICA!"), la seconda lo fa girare confuso ("GIRA GIRA!"), l'ultima lo sbalza in aria ("SORPRESA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEXTS = { "APPICCICA!", "GIRA GIRA!", "SORPRESA!" }

	local function hunt(rec, spot)
		local u = S.owner(rec)
		if not (u and u.alive and u.root and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or spot or S.front(u, 14))
		S.base(u, item, { pos = P + UP * 2 }, rec.ps)
		local dir = G.flatDir(G.pos(u), P)
		local s = math.clamp(item.size or 1, 0.7, 1.6)
		for i = 1, 3 do
			local col = G.fxColor(item.fx, item.colors[i] or item.colors[1] or Color3.fromRGB(255, 180, 220))
			local ang = math.atan2(dir.Z, dir.X) + math.pi + (i - 2) * 2.1
			local at = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2
			local egg = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.5, 1.1) * s, color = col, life = 3.2 })
			local band = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.15, 1.15) * s, color = Color3.new(1, 1, 1), life = 3.2 })
			local tCrack = 0.9 + (i - 1) * 0.55
			-- esce da terra e trema sempre di piu'
			S.anim(tCrack, function(a)
				if egg.Parent then
					local rise = math.min(1, a * 4)
					local wob = math.sin(a * 40) * 0.25 * a
					local cf = CFrame.new(at + UP * (-0.6 + 1.4 * rise) * s) * CFrame.Angles(wob, 0, -wob)
					egg.CFrame = cf
					band.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
			S.seq({
				{ tCrack - 0.65, function()
					S.warn(at, 3.2, 0.65, col)
					S.say(egg, "CRIC... CRIC...", col, 0.6)
				end },
				{ tCrack, function()
					S.remove(egg)
					S.remove(band)
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.fx("pop", { c = col, pos = at + UP, r = 3 })
					S.show("confetti", at + UP, { c = col, n = 10 })
					S.show("label", at + UP * 4, { tx = TEXTS[i], c = col, size = 0.9 })
					local opts = { knock = 6, fx = item.fx, bag = rec }
					if i == 3 then
						opts.knock = 30
						opts.up = 26
					end
					local _, list = S.hit(u, at, 3.2, (i == 3 and 8 or 5) * k, opts)
					for j = 1, #list do
						local o = list[j].u
						if i == 1 then
							S.status(o, "glue", 1.2, 1, u)
						elseif i == 2 then
							S.status(o, "confuse", 1.4, 1, u)
						end
					end
				end },
			})
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			G.after(0.2, function()
				hunt(rec, spot)
			end, "uova nascoste")
		end,
	}
end
