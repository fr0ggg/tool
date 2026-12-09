-- CERCATUBI (stella N, strike): bip bip, i fulmini che trovano i nemici partono come sempre. In piu' il
-- cercatubi gigante scivola per terra giocando ad acqua e fuoco: "FREDDO...", "TIEPIDO...", "BOLLENTE!",
-- con i bip sempre piu' fitti. Sotto il nemico trova la trave giusta e ci segna una X: "SEGNO QUI!" (il
-- cerchio e' l'avviso). Dall'alto cala in piedi attorno a lui una grande CORNICE dorata, "CHE BEL QUADRO!",
-- ma e' storta: pende di qua, pende di la'... finche' "DRITTO! TAC!", si raddrizza di scatto e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 40)
	local GREEN = Color3.fromRGB(90, 255, 120)
	local GOLD = Color3.fromRGB(230, 180, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			local L = 4
			local start = S.ground(G.pos(u) + dir * 3)
			local scan = S.part({ size = Vector3.new(1.8, 0.7, 2.8), color = cY, life = L })
			local screen = S.part({ size = Vector3.new(1.2, 0.1, 1), color = GREEN, neon = true, life = L })
			local st = { pos = start, d = dir }
			S.loop(function(dt, t)
				if not scan.Parent then
					return false
				end
				local cf = S.face(st.pos + UP * 0.5, st.d)
				scan.CFrame = cf
				screen.CFrame = cf * CFrame.new(0, 0.38, -0.3)
				return S.alive(rec)
			end, L)
			S.say(scan, "BIP?", cY, 0.5)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(start, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local mid = start:Lerp(P, 0.5)
				local pts = { start, mid + side * 4, P - side * 3 - d * 1.5, P }
				local words = { { "FREDDO...", Color3.fromRGB(120, 170, 255) }, { "TIEPIDO...", Color3.fromRGB(255, 200, 90) }, { "BOLLENTE!", Color3.fromRGB(255, 70, 40) } }
				-- tre tratti a zig-zag, a ogni tappa un bip e una parola
				for i = 1, 3 do
					G.after((i - 1) * 0.33, function()
						if not scan.Parent then
							return
						end
						local a0, a1 = pts[i], pts[i + 1]
						local dd = G.flatDir(a0, a1)
						if dd.Magnitude > 0.1 then
							st.d = dd
						end
						S.anim(0.3, function(a)
							st.pos = a0:Lerp(a1, a)
						end, function()
							S.show("label", a1 + UP * 4, { tx = words[i][1], c = words[i][2], size = 0.6 + i * 0.15 })
							screen.Color = words[i][2]
						end)
					end, "cercatubi passo")
				end
				-- la cornice del quadro: cade in piedi attorno al nemico, poi si mette storta e si raddrizza di scatto
				local W, H = 5, 6.5
				local bars = {
					S.part({ size = Vector3.new(W + 0.6, 0.6, 0.5), color = GOLD, mat = "Metal", life = L - 0.3, transp = 1 }),
					S.part({ size = Vector3.new(W + 0.6, 0.6, 0.5), color = GOLD, mat = "Metal", life = L - 0.3, transp = 1 }),
					S.part({ size = Vector3.new(0.6, H, 0.5), color = GOLD, mat = "Metal", life = L - 0.3, transp = 1 }),
					S.part({ size = Vector3.new(0.6, H, 0.5), color = GOLD, mat = "Metal", life = L - 0.3, transp = 1 }),
				}
				local OFF = { CFrame.new(0, H / 2, 0), CFrame.new(0, -H / 2, 0), CFrame.new(-W / 2, 0, 0), CFrame.new(W / 2, 0, 0) }
				local xs = {}
				for i = 1, 2 do
					xs[i] = S.part({ size = Vector3.new(3.4, 0.12, 0.4), color = c, neon = true, life = L - 0.3, transp = 1 })
				end
				local fr = { y = 14, tilt = 0 }
				S.loop(function()
					if not bars[1].Parent then
						return false
					end
					local cf = CFrame.lookAt(P + UP * (H / 2 + 0.3 + fr.y), P + UP * (H / 2 + 0.3 + fr.y) + d) * CFrame.Angles(0, 0, fr.tilt)
					for i = 1, 4 do
						bars[i].CFrame = cf * OFF[i]
					end
					for i = 1, 2 do
						xs[i].CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, (i == 1) and 0.785 or -0.785, 0)
					end
					return S.alive(rec)
				end, L)
				local function tilt(to, tm)
					local from = fr.tilt
					S.anim(tm, function(a)
						fr.tilt = from + (to - from) * S.ease.out(a)
					end)
				end
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						xs[1].Transparency = 0.2
						xs[2].Transparency = 0.2
						S.say(scan, "TROVATA LA TRAVE! SEGNO QUI!", cY, 0.8)
						S.warn(P, 3.2, 1.4, c)
						S.show("sparkle", P + UP, { c = GREEN, n = 8 })
					end },
					{ 1.3, function()
						for i = 1, 4 do
							bars[i].Transparency = 0
						end
						S.anim(0.25, function(a)
							fr.y = 14 * (1 - a * a)
						end, function()
							S.fx("thud", { pos = P, r = 2.5 })
							S.say(P + UP * 8, "CHE BEL QUADRO!", GOLD, 0.6)
						end)
					end },
					{ 1.65, function()
						tilt(-0.35, 0.2)
						S.show("label", P + UP * 8, { tx = "STORTO...", c = GOLD, size = 0.8 })
					end },
					{ 1.95, function()
						tilt(0.35, 0.2)
						S.show("label", P + UP * 8, { tx = "...ANCORA STORTO!", c = GOLD, size = 0.8 })
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						tilt(0, 0.06)
						S.show("label", P + UP * 9, { tx = "DRITTO! TAC!", c = cY, size = 1.3 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.2, 11 * k, { knock = 20, up = 6, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						S.say(scan, "BIP BIP... PERFETTO!", GREEN, 0.6)
					end },
					{ 3.1, function()
						for i = 1, 4 do
							S.fade(bars[i], 0.3)
						end
						S.fade(xs[1], 0.3)
						S.fade(xs[2], 0.3)
						S.fade(scan, 0.3)
						S.fade(screen, 0.3)
					end },
				})
			end, "cercatubi")
		end,
	}
end
