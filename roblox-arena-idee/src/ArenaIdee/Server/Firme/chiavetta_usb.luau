-- CHIAVETTA USB (stella S, throw): la chiavetta che non entra mai al primo colpo e rimbalza resta. In piu'
-- accanto al nemico atterra una CHIAVETTA GIREVOLE gigante, di quelle col coperchio di metallo che ruota.
-- Non sa mai qual e' il verso giusto: "QUALE VERSO?". Il coperchio fa un giro intero rasoterra, "NO!", e
-- un altro piu' veloce, "NEMMENO!" (l'anello a terra e' l'avviso), spazzando il nemico. Poi la chiavetta
-- si capovolge: "ECCO, COSI'!", e il coperchio si richiude, "CLIC!", con un colpo che lo fa volare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 110, 220)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local LED = Color3.fromRGB(120, 255, 140)
	local R = 7.5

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLUE
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = d:Cross(UP).Unit
				-- perno della chiavetta: un po' di lato, cosi' il coperchio passa sul nemico
				local K = P + sd * 4
				local LIFE = 3.9
				local body = S.part({ size = Vector3.new(2.4, 1.2, 6), color = cB, life = LIFE })
				local plug = S.part({ size = Vector3.new(1.8, 0.7, 2), color = cS, mat = "Metal", life = LIFE })
				local hole1 = S.part({ size = Vector3.new(0.4, 0.1, 0.4), color = Color3.fromRGB(30, 30, 30), life = LIFE })
				local hole2 = S.part({ size = Vector3.new(0.4, 0.1, 0.4), color = Color3.fromRGB(30, 30, 30), life = LIFE })
				local led = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = LED, neon = true, life = LIFE })
				local pin = S.part({ shape = "Cylinder", size = Vector3.new(2, 1, 1), color = cS, mat = "Metal", life = LIFE })
				local cover = S.part({ size = Vector3.new(2.8, 0.25, R), color = cS, mat = "Metal", life = LIFE })
				-- ang = rotazione del coperchio, flip = capriola della chiavetta, drop = arrivo dal cielo
				local st = { ang = math.atan2(-d.Z, -d.X), flip = 0, drop = 12 }
				local bodyDir = -sd
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local base = CFrame.lookAt(K + UP * (0.8 + st.drop), K + UP * (0.8 + st.drop) + bodyDir) * CFrame.Angles(0, 0, st.flip)
					body.CFrame = base * CFrame.new(0, 0, -2)
					plug.CFrame = base * CFrame.new(0, 0, -6)
					hole1.CFrame = base * CFrame.new(-0.4, 0.38, -6.3)
					hole2.CFrame = base * CFrame.new(0.4, 0.38, -6.3)
					led.CFrame = base * CFrame.new(0, 0.6, -1)
					pin.CFrame = CFrame.new(K + UP * (1 + st.drop)) * CFrame.Angles(0, 0, math.pi / 2)
					local cd = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
					local cc = K + cd * (R / 2) + UP * (1.6 + st.drop)
					cover.CFrame = CFrame.lookAt(cc, cc + cd)
					led.Transparency = (math.floor(t * 8) % 2 == 0) and 0 or 0.7
					return S.alive(rec)
				end, LIFE)
				S.anim(0.3, function(a)
					st.drop = 12 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = K, r = 3 })
					S.say(body, "QUALE VERSO?", cB, 0.8)
				end)
				-- un giro del coperchio: spazza col segmento perno-punta a ogni frame
				local function lap(t0, time, dmg, txt)
					G.after(t0, function()
						local seen = {}
						local a0 = st.ang
						local lastTip = K + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R
						S.anim(time, function(a)
							st.ang = a0 + a * math.pi * 2
							if not (S.alive(rec) and u.alive) then
								return
							end
							local tip = K + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R
							S.sweep(u, K, tip, 1.4, dmg, { knock = 10, fx = item.fx, bag = rec }, seen)
							S.sweep(u, lastTip, tip, 1.4, dmg, { knock = 10, fx = item.fx, bag = rec }, seen)
							lastTip = tip
						end, function()
							S.say(body, txt, c, 0.5)
							S.show("label", P + UP * 4, { tx = "SWISH!", c = cS, size = 0.9 })
						end)
					end, "chiavetta giro")
				end
				G.after(0.4, function()
					S.warn(K, R, 0.8, c)
				end, "chiavetta avviso 1")
				lap(0.95, 0.5, 4 * k, "NO!")
				G.after(1.5, function()
					S.warn(K, R, 0.8, c)
				end, "chiavetta avviso 2")
				lap(2.1, 0.35, 4 * k, "NEMMENO!")
				S.seq({
					{ 2.5, function()
						S.anim(0.3, function(a)
							st.flip = math.pi * S.ease.inOut(a)
							st.drop = 3 * math.sin(a * math.pi)
						end)
						S.say(body, "ECCO, COSI'!", LED, 0.6)
						S.warn(P, 4, 0.6, c)
					end },
					{ 3.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local a0 = st.ang
						local target = math.atan2(bodyDir.Z, bodyDir.X)
						while target < a0 do
							target = target + math.pi * 2
						end
						S.anim(0.1, function(a)
							st.ang = a0 + (target - a0) * a
						end)
						S.show("label", P + UP * 5, { tx = "CLIC!", c = LED, size = 1.4 })
						S.show("ring", K + UP, { c = cS, r = 7 })
						S.hit(u, P, 4, 8 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for _, p in ipairs({ body, plug, hole1, hole2, led, pin, cover }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "chiavetta_usb")
		end,
	}
end
