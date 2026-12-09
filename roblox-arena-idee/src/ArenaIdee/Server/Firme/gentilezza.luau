-- GENTILEZZA (stella R, shoot): i complimenti gentili incantano il nemico e a te ridanno vita, come sempre.
-- Al primo colpo e poi ogni tre, ai due lati del nemico spuntano due SIGNORI GENTILISSIMI col cilindro, che
-- non la smettono piu' di ringraziarsi: "GRAZIE!" e giu' un inchino, "PREGO!" e giu' l'altro, e ogni
-- volta il cilindro gli arriva in testa (il cerchio e' l'avviso). Alla fine, insieme: "NO, GRAZIE A LEI!",
-- doppio inchino profondissimo che lo fa saltare in aria, tutto incantato da tanta educazione.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 180)
	local SUITS = { Color3.fromRGB(70, 110, 200), Color3.fromRGB(120, 180, 90) }
	local SKIN = Color3.fromRGB(255, 220, 190)
	local BLACK = Color3.fromRGB(35, 35, 40)

	local function polite(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.gentT = G.now() + 3.4
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local L = 3.3
		local men = {}
		for i = 1, 2 do
			men[i] = {
				body = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = item.colors[i + 1] or SUITS[i], life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SKIN, life = L }),
				brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2, 2), color = BLACK, life = L }),
				hat = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = BLACK, life = L }),
				bow = 0,
			}
		end
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local st = { rise = 0 }
			S.loop(function()
				if not men[1].body.Parent then
					return false
				end
				for i = 1, 2 do
					local m = men[i]
					local sx = (i == 1) and 1 or -1
					local hip = P + side * sx * 3.4 + UP * (2 - 6 * (1 - st.rise))
					-- guarda il nemico; l'inchino ruota il busto in avanti attorno al fianco
					local cf = CFrame.lookAt(hip, hip - side * sx) * CFrame.Angles(-m.bow * 1.45, 0, 0)
					m.body.CFrame = cf * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					m.head.CFrame = cf * CFrame.new(0, 3.6, 0)
					m.brim.CFrame = cf * CFrame.new(0, 4.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					m.hat.CFrame = cf * CFrame.new(0, 4.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return true
			end, L)
			S.anim(0.35, function(a)
				st.rise = S.ease.back(a)
			end)
			local function bow(list, word, dmg, opts)
				for _, i in ipairs(list) do
					S.say(men[i].head, word, cP, 0.6)
					S.anim(0.18, function(a)
						men[i].bow = a
					end, function()
						S.anim(0.25, function(a)
							men[i].bow = 1 - a
						end)
					end)
				end
				G.after(0.18, function()
					if u.alive then
						S.show("label", P + UP * 5, { tx = "TOC!", c = c, size = 0.9 })
						local n, hitList = S.hit(u, P, 2.8, dmg, opts)
						if opts.charm then
							for j = 1, #hitList do
								S.status(hitList[j].u, "charm", 1)
							end
						end
					end
				end, "gentilezza")
			end
			S.warn(P, 2.8, 1.25, c)
			S.seq({
				{ 0.6, function()
					bow({ 1 }, "GRAZIE!", 4 * k, { knock = 6, fx = item.fx, bag = w })
				end },
				{ 1.05, function()
					bow({ 2 }, "PREGO!", 4 * k, { knock = 6, fx = item.fx, bag = w })
					S.warn(P, 3.4, 1.0, cP)
				end },
				{ 1.75, function()
					S.show("label", P + UP * 8, { tx = "NO, GRAZIE A LEI!", c = cP, size = 1.1 })
					S.show("sparkle", P + UP * 4, { c = cP, n = 6 })
				end },
				{ 1.85, function()
					bow({ 1, 2 }, "INCHINO!", 8 * k, { knock = 10, up = 22, fx = item.fx, bag = w, charm = true })
				end },
				{ 2.6, function()
					S.anim(0.3, function(a)
						st.rise = 1 - a
					end)
				end },
				{ 2.9, function()
					for i = 1, 2 do
						for _, p in ipairs({ men[i].body, men[i].head, men[i].brim, men[i].hat }) do
							S.remove(p)
						end
					end
				end },
			})
		end, "gentilezza")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.gentT or 0) then
				return
			end
			polite(ps, item, w)
		end,
	}
end
