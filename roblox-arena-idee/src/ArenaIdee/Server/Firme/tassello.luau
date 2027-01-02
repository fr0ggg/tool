-- TASSELLO (stella Q, trap): i tasselli che inchiodano restano. In piu' attorno al nemico spunta da terra un
-- TASSELLO gigante di plastica, quattro alette tutte intorno a lui (il cerchio e' l'avviso): "TASSELLO!".
-- Dall'alto scende una vite enorme che gira, "AVVITA...", e piu' entra piu' le alette si aprono come i petali
-- di un fiore: "SI ESPANDE!", e lui resta bloccato in mezzo. Ma la vite e' troppo grossa: "TROPPO STRETTO!",
-- le alette si richiudono di scatto, "CLAC!", e il nemico salta fuori come un tappo: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLAST = Color3.fromRGB(215, 215, 205)
	local YEL = Color3.fromRGB(240, 200, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PLAST
				local cY = item.colors[2] or YEL
				local c = G.fxColor(item.fx, cY)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.9
				local fins = {}
				for i = 1, 4 do
					fins[i] = S.part({ size = Vector3.new(2.2, 5, 0.5), color = cP, life = L })
				end
				local flange = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 6.4, 6.4), color = cY, life = L })
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(6, 1, 1), color = STEEL, mat = "Metal", life = L })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.6, 2.6), color = STEEL, mat = "Metal", life = L })
				local slot = S.part({ size = Vector3.new(0.35, 0.25, 2.2), color = Color3.fromRGB(80, 80, 90), mat = "Metal", life = L })
				-- st.up: uscita da terra; st.open: apertura delle alette (0 dritte, 1 a fiore, -0.3 chiuse)
				local st = { up = 0, open = 0, y = 16, sp = 0, spd = 0, show = true }
				S.loop(function(dt, t)
					if not flange.Parent then
						return false
					end
					st.sp = st.sp + st.spd * dt
					local base = P + UP * (-5 + 5 * st.up)
					for i = 1, 4 do
						local ang = (i - 1) * math.pi / 2
						fins[i].CFrame = CFrame.new(base) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -2.6) * CFrame.Angles(-0.9 * st.open, 0, 0) * CFrame.new(0, 2.5, 0)
					end
					flange.CFrame = CFrame.new(P + UP * (0.25 - 1 + st.up)) * ROT
					local S0 = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.sp, 0)
					shaft.CFrame = S0 * CFrame.new(0, 3, 0) * ROT
					head.CFrame = S0 * CFrame.new(0, 6.2, 0) * ROT
					slot.CFrame = S0 * CFrame.new(0, 6.5, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.up = S.ease.back(a)
				end)
				S.fx("uproot", { pos = P, r = 3 })
				S.say(P + UP * 7, "TASSELLO!", cY, 0.7)
				S.warn(P, 3.2, 0.95, c)
				S.seq({
					{ 0.25, function()
						st.spd = 10
						S.anim(0.75, function(a)
							st.y = 16 - 9 * S.ease.out(a)
						end)
						S.say(head, "AVVITA...", STEEL, 0.6)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "CRIC!", c = STEEL, size = 0.9 })
						S.hit(u, P, 3.2, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.warn(P, 3.4, 0.6, c)
						S.anim(0.6, function(a)
							st.y = 7 - 4 * a
							st.open = S.ease.back(a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SI ESPANDE!", c = cY, size = 1.1 })
						local n, list = S.hit(u, P, 3.4, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.1)
						end
					end },
					{ 2.0, function()
						st.spd = 22
						S.say(P + UP * 9, "TROPPO STRETTO!", c, 0.6)
						S.warn(P, 3.8, 0.7, c)
						S.show("shake", P, { r = 18, size = 0.4 })
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.open = 1 - 1.3 * a
						end)
						st.spd = 0
						S.anim(0.5, function(a)
							st.y = 3 + 14 * S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "CLAC!", c = cP, size = 1 })
						S.show("label", P + UP * 9, { tx = "POP!", c = c, size = 1.4 })
						S.fx("pop", { c = c, pos = P + UP * 2, r = 3 })
						S.hit(u, P, 3.8, 8 * k, { knock = 6, up = 12, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						for _, p in ipairs({ fins[1], fins[2], fins[3], fins[4], flange, shaft, head, slot }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "tassello")
		end,
	}
end
