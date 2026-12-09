-- MAZZUOLO (stella I, melee): i colpi gommosi che fanno rimbalzare restano. Al primo colpo e poi ogni quarto
-- il mazzuolo di gomma gigante gioca all'acchiappa-talpe con l'OMBRA del nemico: l'ombra si stacca dai suoi
-- piedi e scappa di qua e di la'. "TOC!"... mancata, "HIHI!". "TOC!"... mancata ancora. Poi l'ombra torna a
-- nascondersi sotto di lui (il cerchio e' l'avviso) e il terzo colpo la prende in pieno: "AHI! LA MIA OMBRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(25, 20, 35)

	local function whack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		local k = S.mul(item)
		local rubber = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local wood = item.colors[2] or Color3.fromRGB(210, 180, 130)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local P0 = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 20))
		local d = G.flatDir(G.pos(u), P0)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4, 4), color = SHADOW, transp = 0.3, life = L })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.2, 2.2), color = rubber, life = L })
		local stick = S.part({ size = Vector3.new(0.5, 0.5, 4.5), color = wood, mat = "Wood", life = L })
		local st = { off = side * 3.5, lock = nil, m = P0 + UP * 7, flat = 1 }
		local function spos()
			if st.lock then
				return st.lock
			end
			local b = (e and e.alive) and S.ground(G.pos(e)) or P0
			return b + st.off
		end
		S.loop(function(dt, t)
			if not (head.Parent and u.alive) then
				return false
			end
			local q = spos() + UP * 0.08
			shadow.Size = Vector3.new(0.12, 4 * st.flat, 4 / st.flat)
			shadow.CFrame = CFrame.new(q) * CFrame.Angles(0, t * 3, math.pi / 2)
			head.CFrame = S.face(st.m, d) * CFrame.Angles(0, math.pi / 2, 0)
			stick.CFrame = CFrame.lookAt(st.m - d * 2.4 + UP * 0.6, st.m - d * 4.2 + UP * 2)
			return true
		end, L)
		S.say(u.model, "ACCHIAPPA L'OMBRA!", wood, 0.8)
		-- un colpo: il mazzuolo si alza sopra l'ombra, poi giu'
		local function bonk(t0, final)
			G.after(t0, function()
				if not (head.Parent and u.alive) then
					return
				end
				local aim = spos()
				if final then
					st.lock = aim
					S.warn(aim, 3.6, 0.6, c)
					S.say(aim + UP * 5, "...QUI SOTTO!", c, 0.6)
				else
					S.warn(aim, 2.4, 0.5, wood)
				end
				local m0 = st.m
				S.anim(0.4, function(a)
					st.m = m0:Lerp(aim + UP * 7, S.ease.out(a))
				end)
				G.after(final and 0.45 or 0.38, function()
					if not (head.Parent and u.alive) then
						return
					end
					if not final then
						-- l'ombra scappa un attimo prima del colpo
						local o0 = st.off
						local o1 = (t0 < 0.5) and (side * -4.5 + d * 1.5) or (side * 4 - d * 2)
						S.anim(0.18, function(a)
							st.off = o0:Lerp(o1, a)
						end)
					end
					S.anim(0.14, function(a)
						st.m = (aim + UP * 7):Lerp(aim + UP * 1.4, a * a)
					end, function()
						if not u.alive then
							return
						end
						S.fx("thud", { pos = aim, r = final and 4 or 2 })
						if final then
							st.flat = 2
							S.show("label", aim + UP * 6, { tx = "TOC!!", c = c, size = 1.5 })
							S.show("ring", aim, { c = c, r = 5 })
							S.hit(u, aim, 3.6, 8 * k, { knock = 9, up = 8, stun = 0.6, fx = item.fx, bag = w })
							S.say(aim + UP * 4, "AHI! LA MIA OMBRA!", Color3.fromRGB(255, 255, 255), 1.1)
							S.fade(head, 0.5)
							S.fade(stick, 0.5)
							S.fade(shadow, 0.7)
						else
							S.show("label", aim + UP * 4, { tx = "TOC!", c = wood, size = 0.9 })
							S.say(spos() + UP * 3, "HIHI!", SHADOW, 0.5)
							S.hit(u, aim, 2.4, 2 * k, { knock = 4, fx = item.fx, bag = w })
							st.m = aim + UP * 3
						end
					end)
				end, "mazzuolo colpo")
			end, "mazzuolo alza")
		end
		bonk(0.15, false)
		bonk(0.85, false)
		G.after(1.5, function()
			-- l'ombra torna sotto ai suoi piedi
			local o0 = st.off
			S.anim(0.2, function(a)
				st.off = o0:Lerp(Vector3.new(), a)
			end)
		end, "mazzuolo torna")
		bonk(1.75, true)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tileBusy or 0) then
				return
			end
			w.tileBusy = G.now() + 2.8
			whack(ps, item, w)
		end,
	}
end
