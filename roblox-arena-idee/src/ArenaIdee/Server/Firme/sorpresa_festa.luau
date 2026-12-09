-- FESTA A SORPRESA (stella R, trap): il pacco a sorpresa che lascia a bocca aperta resta. In piu' attorno al
-- nemico spuntano quattro pacchi regalo e su di lui si accende un faro: "SSST... ZITTI TUTTI!", i coperchi
-- tremano (il cerchio avvisa). Poi "SORPRESA!": i coperchi saltano e da ogni pacco parte una stella filante
-- che gli si attacca addosso, mentre piovono i coriandoli. I pacchi gli ballano attorno in girotondo come
-- intorno a un palo della festa, i nastri si attorcigliano... e "EVVIVA!": si strappano e lui salta in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(235, 60, 160)
	local GOLD = Color3.fromRGB(245, 195, 60)
	local AZURE = Color3.fromRGB(80, 190, 240)
	local N = 4

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or FUCHSIA, item.colors[2] or GOLD, item.colors[3] or AZURE, item.colors[2] or GOLD }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 2.9
				local box, lid, rib = {}, {}, {}
				for i = 1, N do
					box[i] = S.part({ size = Vector3.new(1.8, 1.8, 1.8), color = cols[i], life = L })
					lid[i] = S.part({ size = Vector3.new(2.1, 0.45, 2.1), color = cols[(i % N) + 1], life = L })
					rib[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = cols[((i + 1) % N) + 1], neon = true, transp = 1, life = L })
				end
				local st = { rise = 0, rattle = 0, open = 0, ang = 0, speed = 0, r = 5, rib = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and box[1].Parent) then
						return false
					end
					st.ang = st.ang + st.speed * dt
					local hub = P + UP * 3
					for i = 1, N do
						local a = st.ang + i * math.pi * 2 / N
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local B = P + out * st.r + UP * (0.9 - 2 * (1 - st.rise) + math.abs(math.sin(t * 9 + i)) * 0.5 * (st.speed > 0 and 1 or 0))
						box[i].CFrame = S.face(B, -out)
						local jig = math.sin(t * 30 + i) * 0.12 * st.rattle
						lid[i].CFrame = S.face(B + UP * (1.1 + st.open * 3), -out) * CFrame.Angles(jig + st.open * 1.2, 0, jig)
						if st.rib > 0 then
							local twist = Vector3.new(math.cos(a + 0.8), 0, math.sin(a + 0.8)) * 0.6
							bar(rib[i], B + UP * 0.9, hub + twist * st.rib, 0.2)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("spot", P, { c = Color3.fromRGB(255, 245, 200), r = 3, dur = 0.9 })
				S.say(P + UP * 8, "SSST... ZITTI TUTTI!", cols[3], 0.9)
				S.warn(P, 3.4, 0.85, c)
				st.rattle = 1
				S.seq({
					{ 0.85, function()
						st.rattle = 0
						S.anim(0.25, function(a)
							st.open = S.ease.out(a)
						end)
						for i = 1, N do
							rib[i].Transparency = 0
						end
						st.rib = 1
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SORPRESA!", c = cols[1], size = 1.5 })
						S.show("confetti", P + UP * 6, { c = cols[1], c2 = cols[3], n = 18 })
						S.hit(u, P, 3.4, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 4.5, { tx = "!", c = cols[2], n = 4, mode = "orbit", r = 1.5 })
					end },
					{ 1.1, function()
						S.anim(0.75, function(a)
							st.speed = 7 * a
							st.r = 5 - 1.5 * a
						end)
						S.warn(P, 4, 0.75, c)
					end },
					{ 1.85, function()
						st.speed = 0
						st.rib = 0
						for i = 1, N do
							rib[i].Transparency = 1
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "EVVIVA!", c = cols[2], size = 1.4 })
						S.show("firework", P + UP * 2, { c = cols[1], c2 = cols[3], n = 3 })
						local _, list = S.hit(u, P, 4, 7 * k, { knock = 6, up = 18, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.4)
						end
					end },
					{ 2.25, function()
						st.on = false
						for i = 1, N do
							S.fade(box[i], 0.4)
							S.fade(lid[i], 0.4)
							S.fade(rib[i], 0.2)
						end
					end },
				})
			end, "sorpresa_festa")
		end,
	}
end
