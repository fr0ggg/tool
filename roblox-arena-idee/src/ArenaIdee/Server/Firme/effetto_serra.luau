-- EFFETTO SERRA (stella T, aura): la cappa tiepida che resta sul campo c'e' sempre. In piu' attorno al nemico
-- sale una CUPOLA DI VETRO tutta sua, col termometro che sale: "CHE CALDUCCIO...". Dentro le piantine adorano
-- il tepore: i rampicanti si arrampicano sul vetro e i fiori SBOCCIANO tutti insieme, impigliandolo. Poi l'aria
-- calda vuole uscire: la cupola trema (il cerchio e' l'avviso) e "SI SOLLEVA!" come una mongolfiera, portandolo su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 235, 255)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local WARM = Color3.fromRGB(255, 220, 110)
	local RED = Color3.fromRGB(230, 60, 50)
	local FLOWERS = { Color3.fromRGB(255, 120, 170), Color3.fromRGB(255, 230, 80), Color3.fromRGB(170, 120, 255), Color3.fromRGB(255, 150, 60) }
	local NV, NF, R = 8, 4, 6.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WARM
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.6
				local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GLASS, mat = "Glass", transp = 0.7, life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cW, mat = "Metal", life = L })
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = Color3.fromRGB(250, 250, 250), transp = 0.3, life = L })
				local mercury = S.part({ size = Vector3.new(0.35, 0.2, 0.35), color = RED, neon = true, life = L })
				local vines, fl = {}, {}
				for i = 1, NV do
					vines[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LEAF, transp = 1, life = L })
				end
				for i = 1, NF do
					fl[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = FLOWERS[i], transp = 1, life = L })
				end
				-- r = raggio della cupola (0..1), lift = quanto e' salita, grow = rampicanti, bloom = fiori, wob = tremolio
				local st = { r = 0, lift = 0, grow = 0, bloom = 0, wob = 0, temp = 0 }
				local TH = P + Vector3.new(R + 1.2, 0, 0)
				S.loop(function(dt, tt)
					if st.gone or not dome.Parent then
						return false
					end
					local C = P + UP * st.lift
					local w = 1 + math.sin(tt * 40) * 0.04 * st.wob
					local rr = R * st.r * w
					dome.Size = Vector3.new(rr * 2 + 0.1, rr * 2 + 0.1, rr * 2 + 0.1)
					dome.CFrame = CFrame.new(C)
					knob.CFrame = CFrame.new(C + UP * (rr + 0.3))
					tube.CFrame = CFrame.new(TH + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
					local hm = 0.2 + 3.6 * st.temp
					mercury.Size = Vector3.new(0.35, hm, 0.35)
					mercury.CFrame = CFrame.new(TH + UP * (hm / 2))
					for i = 1, NV do
						-- spirale di foglie che sale sul vetro
						local s = math.min(1, st.grow * 1.3 - (i - 1) * 0.04)
						local an = i * 2.4 + s * 3
						local el = s * 1.35
						local p = C + Vector3.new(math.cos(an) * math.cos(el), math.sin(el), math.sin(an) * math.cos(el)) * (rr - 0.3)
						vines[i].CFrame = CFrame.new(p)
						vines[i].Transparency = (s > 0.02 and st.r > 0.5) and 0 or 1
					end
					for i = 1, NF do
						local an = i * math.pi * 2 / NF + 0.4
						local p = C + Vector3.new(math.cos(an) * 0.7, 0.6, math.sin(an) * 0.7) * (rr - 0.4)
						local sz = 0.2 + 1.8 * st.bloom
						fl[i].Size = Vector3.new(sz, sz * 0.6, sz)
						fl[i].CFrame = CFrame.new(p)
						fl[i].Transparency = st.bloom > 0.05 and 0 or 1
					end
					return true
				end, L)
				S.warn(P, 4.6, 1.0, c)
				S.anim(0.5, function(a)
					st.r = S.ease.back(a)
				end)
				S.anim(1.6, function(a)
					st.temp = a
				end)
				S.say(knob, "CHE CALDUCCIO...", cW, 0.9)
				S.seq({
					{ 0.35, function()
						S.anim(0.65, function(a)
							st.grow = a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.bloom = S.ease.back(a)
						end)
						S.show("confetti", P + UP * 4, { c = FLOWERS[1], n = 14 })
						S.show("label", P + UP * 8, { tx = "SBOCCIA TUTTO!", c = FLOWERS[1], size = 1.1 })
						S.hit(u, P, 4.6, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						st.wob = 1
						S.warn(P, 4.6, 0.7, c)
						S.say(knob, "ARIA CALDA...", cW, 0.6)
					end },
					{ 2.1, function()
						st.wob = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SI SOLLEVA!", c = cW, size = 1.3 })
						S.show("sparkle", P + UP * 2, { c = cW, n = 12 })
						S.hit(u, P, 4.6, 8 * k, { knock = 6, up = 34, fx = item.fx, bag = rec })
						S.anim(1.0, function(a)
							st.lift = 16 * S.ease.inOut(a)
						end)
					end },
					{ 3.1, function()
						st.gone = true
						S.fade(dome, 0.45)
						S.fade(knob, 0.45)
						S.fade(tube, 0.45)
						S.fade(mercury, 0.45)
						for i = 1, NV do
							S.fade(vines[i], 0.45)
						end
						for i = 1, NF do
							S.fade(fl[i], 0.45)
						end
					end },
				})
			end, "effetto serra")
		end,
	}
end
