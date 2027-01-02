-- SCHEDARIO (stella K, uproot): strappi lo schedario e lo scagli come sempre. In piu' alle spalle del
-- nemico sale dal pavimento un secondo schedario che fruga da solo: "CERCO... CERCO...", i cassetti si
-- aprono e chiudono a scatti e le schede volano fuori (il cerchio e' l'avviso). "TROVATO!": i tre
-- cassetti A-F, G-M, N-Z partono come pugni uno dopo l'altro, poi tutti insieme: "SCHEDATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local DARK = Color3.fromRGB(70, 72, 80)
	local CARD = Color3.fromRGB(250, 245, 225)
	local TAGS = { "A-F", "G-M", "N-Z" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local B = P + d * 3.4
				local body = S.part({ size = Vector3.new(4, 7, 3.5), color = cS, mat = "Metal", life = L })
				local drawers, handles, tags = {}, {}, {}
				for i = 1, 3 do
					drawers[i] = S.part({ size = Vector3.new(3.5, 1.9, 3.3), color = cS:Lerp(DARK, 0.25), mat = "Metal", life = L })
					handles[i] = S.part({ size = Vector3.new(1, 0.25, 0.3), color = DARK, mat = "Metal", life = L })
					tags[i] = S.part({ size = Vector3.new(1.2, 0.45, 0.06), color = CARD, life = L })
				end
				local st = { y = -7.2, out = { 0, 0, 0 }, shake = 0 }
				local H = { -2.3, 0, 2.3 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local cf = S.face(B + UP * (3.5 + st.y), -d) * CFrame.new(math.sin(t * 50) * st.shake, 0, 0)
					body.CFrame = cf
					for i = 1, 3 do
						local dcf = cf * CFrame.new(0, H[i], -0.15 - st.out[i])
						drawers[i].CFrame = dcf
						handles[i].CFrame = dcf * CFrame.new(0, -0.2, -1.7)
						tags[i].CFrame = dcf * CFrame.new(0, 0.5, -1.66)
					end
					return true
				end, L)
				S.fx("uproot", { pos = B, r = 3 })
				S.anim(0.35, function(a)
					st.y = -7.2 + 7.2 * S.ease.back(a)
				end)
				S.warn(P, 3.8, 1.3, c)
				for i = 1, 3 do
					G.after(0.3 + i * 0.08, function()
						if drawers[i].Parent then
							S.show("label", drawers[i].Position - d * 2.2 + UP * 0.4, { tx = TAGS[i], c = DARK, size = 0.5 })
						end
					end, "schedario tag")
				end
				-- fruga: cassetti a scatti e schede che volano
				G.after(0.4, function()
					if not body.Parent then
						return
					end
					S.say(body, "CERCO... CERCO...", c, 0.8)
					st.shake = 0.15
					S.anim(0.75, function(a)
						for i = 1, 3 do
							st.out[i] = 0.9 * math.max(0, math.sin(a * 18 + i * 2.1))
						end
					end)
					for j = 1, 4 do
						G.after((j - 1) * 0.17, function()
							if not body.Parent then
								return
							end
							local from = body.Position + UP * 3.6
							local to = S.ground(P + Vector3.new(math.cos(j * 1.9), 0, math.sin(j * 1.9)) * 5) + UP * 0.2
							local card = S.part({ size = Vector3.new(1, 0.05, 0.7), cf = CFrame.new(from), color = CARD, life = 1.4 })
							S.fly(card, from, to, 0.6, 4, function()
								S.fade(card, 0.3)
							end, 3)
						end, "schedario scheda")
					end
				end, "schedario fruga")
				-- tre pugni di cassetto
				local function punch(i, reach, t0)
					S.anim(0.12, function(a)
						st.out[i] = reach * a
					end, function()
						G.after(t0, function()
							S.anim(0.25, function(a)
								st.out[i] = reach * (1 - a)
							end)
						end, "schedario rientra")
					end)
				end
				G.after(1.15, function()
					st.shake = 0
					for i = 1, 3 do
						st.out[i] = 0
					end
					if body.Parent then
						S.say(body, "TROVATO!", c, 0.6)
					end
				end, "schedario trovato")
				for i = 1, 3 do
					G.after(1.3 + (i - 1) * 0.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						punch(i, 3.2, 0.05)
						S.show("label", P + UP * (3 + i), { tx = "TAC!", c = DARK, size = 0.7 })
						S.hit(u, P, 3.8, 2.5 * k, { knock = 6, fx = item.fx, bag = rec })
					end, "schedario pugno")
				end
				G.after(1.75, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 4, 0.55, Color3.fromRGB(255, 80, 60))
					end
				end, "schedario avviso")
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						punch(i, 4.6, 0.3)
					end
					S.show("label", P + UP * 7, { tx = "SCHEDATO!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { c = CARD, n = 10, mode = "wedge" })
					S.hit(u, P, 4, 7 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
				end, "schedario schedato")
				G.after(3, function()
					S.fade(body, 0.2)
					for i = 1, 3 do
						S.fade(drawers[i], 0.2)
						S.fade(handles[i], 0.2)
						S.fade(tags[i], 0.2)
					end
				end, "schedario via")
			end, "schedario")
		end,
	}
end
