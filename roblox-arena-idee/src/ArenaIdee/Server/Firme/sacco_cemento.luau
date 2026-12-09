-- SACCO DI CEMENTO (stella T, throw): il sacco che si sfonda in una nuvola grigia resta. In piu' accanto al
-- nemico atterra in piedi un sacco gigante con scritto "25 KG" e, sul davanti, il cartellino della sicurezza
-- con l'OMINO NERO che solleva. L'omino si stacca dal cartellino e fa lezione: "GINOCCHIA PIEGATE!", si
-- accuccia e solleva il nemico (il cerchio e' l'avviso), "SCHIENA DRITTA!"... ma sul sacco si accende
-- "MAX 25 KG!": "TROPPO PESANTE!", l'omino traballa e cade all'indietro, "TUNF!", e il sacco si affloscia in
-- una nuvola di polvere grigia che lascia il nemico stordito e lento. "RIPASSIAMO DOMANI...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(215, 205, 180)
	local GREY = Color3.fromRGB(165, 165, 170)
	local RED = Color3.fromRGB(210, 55, 45)
	local INK = Color3.fromRGB(25, 25, 30)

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[2] or PAPER
				local cG = item.colors[1] or GREY
				local c = G.fxColor(item.fx, Color3.fromRGB(120, 120, 130))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local Q = P + side * 5.2
				local sack = S.part({ size = Vector3.new(3, 4.4, 1.8), color = cP, mat = "Fabric", life = L })
				local band = S.part({ size = Vector3.new(3.05, 0.6, 1.85), color = RED, mat = "Fabric", life = L })
				local label = S.part({ size = Vector3.new(2, 2, 0.1), color = Color3.new(1, 1, 1), life = L })
				local mini = S.part({ size = Vector3.new(0.25, 1.2, 0.05), color = INK, life = L })
				-- l'omino del cartellino: testa, busto, coscia, stinco, braccio (sagoma piatta nera)
				local man = {}
				man.head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = INK, life = L, transp = 1 })
				for _, n in ipairs({ "torso", "thigh", "shin", "arm" }) do
					man[n] = S.part({ size = Vector3.new(0.55, 0.25, 1), color = INK, life = L, transp = 1 })
				end
				-- drop = caduta del sacco, sag = sacco afflosciato, out = omino fuori (0..1), s = accucciato,
				-- th = angolo del braccio, tilt = traballare, fall = caduta all'indietro
				local st = { drop = 7, sag = 0, out = 0, s = 0, th = 0.3, tilt = 0, fall = 0 }
				local fwd = -side
				local Fpos = P + side * 2.3
				local function bar(p, a, b)
					local v = b - a
					p.Size = Vector3.new(0.55, 0.25, math.max(0.2, v.Magnitude))
					p.CFrame = CFrame.lookAt((a + b) / 2, b, d)
				end
				S.loop(function()
					if not sack.Parent then
						return false
					end
					local h = 4.4 * (1 - 0.75 * st.sag)
					local B = Q + UP * st.drop
					local face = CFrame.lookAt(B + UP * (h / 2), B + UP * (h / 2) - d)
					sack.Size = Vector3.new(3 + st.sag, h, 1.8 + st.sag)
					sack.CFrame = face
					band.CFrame = face * CFrame.new(0, h * 0.3, 0)
					label.CFrame = face * CFrame.new(0, -h * 0.05, -0.95 - st.sag / 2)
					if mini.Parent then
						mini.CFrame = label.CFrame * CFrame.new(0, 0, -0.06)
					end
					-- omino: esce dal cartellino crescendo fino al fianco del nemico
					local sc = 0.3 + 0.7 * st.out
					local base = (label.Position - UP):Lerp(Fpos, st.out)
					local ang = st.tilt - 1.4 * st.fall
					local function W(x, y)
						local xr = x * math.cos(ang) + y * math.sin(ang)
						local yr = -x * math.sin(ang) + y * math.cos(ang)
						return base + (fwd * xr + UP * yr) * sc
					end
					local hh = 3.2 - 1.2 * st.s
					local kx = math.sqrt(math.max(0, 1.6 * 1.6 - (hh / 2) * (hh / 2)))
					local lean = 0.15 * st.s
					local shx, shy = math.sin(lean) * 2.6, hh + math.cos(lean) * 2.6
					bar(man.thigh, W(kx, hh / 2), W(0, hh))
					bar(man.shin, W(0, 0), W(kx, hh / 2))
					bar(man.torso, W(0, hh), W(shx, shy))
					man.head.CFrame = CFrame.new(W(shx + math.sin(lean) * 0.9, shy + 0.9))
					bar(man.arm, W(shx, shy), W(shx + math.sin(st.th) * 2.4, shy - math.cos(st.th) * 2.4))
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.drop = 7 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = Q, r = 2.5 })
					S.say(sack, "25 KG", RED, 0.6)
				end)
				local function say(txt, col, t)
					S.say(Fpos + UP * 7.5, txt, col, t)
				end
				S.seq({
					{ 0.35, function()
						S.remove(mini)
						for _, p in pairs(man) do
							p.Transparency = 0
						end
						S.anim(0.45, function(a)
							st.out = S.ease.out(a)
						end)
						say("SICUREZZA PRIMA DI TUTTO!", Color3.new(1, 1, 1), 0.6)
						S.warn(P, 3.5, 0.95, c)
					end },
					{ 0.85, function()
						say("GINOCCHIA PIEGATE!", Color3.new(1, 1, 1), 0.5)
						S.anim(0.35, function(a)
							st.s = S.ease.out(a)
							st.th = 0.3 + 0.3 * a
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.s = 1 - a
							st.th = 0.6 + 2.1 * S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "SU!", c = cP, size = 1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 0, up = 22, bag = rec })
					end },
					{ 1.6, function()
						say("SCHIENA DRITTA!", Color3.new(1, 1, 1), 0.5)
					end },
					{ 1.9, function()
						S.say(sack, "MAX 25 KG!", RED, 0.7)
						label.Color = RED
						S.warn(P, 4, 0.8, c)
						S.anim(0.7, function(a)
							st.tilt = math.sin(a * math.pi * 6) * 0.18 * (0.5 + a)
						end)
					end },
					{ 2.15, function()
						say("TROPPO PESANTE!", RED, 0.5)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tilt = 0
						S.anim(0.25, function(a)
							st.fall = a * a
							st.th = 2.7 + 0.8 * a
						end)
						S.anim(0.3, function(a)
							st.sag = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "TUNF!", c = cG, size = 1.3 })
						S.show("smoke", Q + UP, { c = cG, c2 = cP, n = 14, r = 6 })
						S.hit(u, P, 4.5, 8 * k, { knock = 12, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.anim(0.3, function(a)
							st.fall = 1 - a
						end)
						say("RIPASSIAMO DOMANI...", Color3.new(1, 1, 1), 0.5)
					end },
					{ 3.45, function()
						S.fade(sack, 0.3)
						S.fade(band, 0.3)
						S.fade(label, 0.3)
						for _, p in pairs(man) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "sacco cemento")
		end,
	}
end
