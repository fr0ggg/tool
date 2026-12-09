-- TRONCHETTO DI NATALE (stella S, throw): il dolce a forma di tronco che rotola e travolge parte come sempre.
-- In piu' davanti a te si posa un secondo tronchetto intero e un coltello da torta gigante lo taglia a fette:
-- "ZAC! ZAC! ZAC!". Le tre fette, con la spirale di crema, si alzano in piedi come ruote e partono rotolando
-- su tre strade diverse che si incrociano proprio sul nemico (il cerchio e' l'avviso): "TUM! TUM! TUUUM!".
-- Per finire dall'alto scende una nuvola di zucchero a velo che lo lascia imbiancato e lento: "SPOLVERATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(95, 55, 30)
	local CREAM = Color3.fromRGB(245, 230, 200)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local SUGAR = Color3.fromRGB(255, 255, 255)
	local N = 3

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CHOC
		local cW = item.colors[3] or CREAM
		local c = G.fxColor(item.fx, cC)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = U + d * 3.5
		local L = 3.6
		local log = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.6, 2.6), color = cC, mat = "Sand", life = L })
		local blade = S.part({ size = Vector3.new(0.15, 2.6, 4), color = STEEL, mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(0.5, 0.6, 1.6), color = cW, life = L })
		local sl = {}
		for i = 1, N do
			sl[i] = {
				outer = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.6, 2.6), color = cC, mat = "Sand", transp = 1, life = L }),
				inner = S.part({ shape = "Cylinder", size = Vector3.new(0.85, 1.7, 1.7), color = cW, transp = 1, life = L }),
				core = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.7, 0.7), color = cC, transp = 1, life = L }),
				on = false, roll = 0, flat = 0,
			}
		end
		local logLen = 6
		local knife = { x = 3, y = 3 }
		local LF = S.face(A + UP * 1.3, d)
		S.loop(function(dt, t)
			if not log.Parent then
				return false
			end
			local cut = LF * CFrame.new(-3 + logLen / 2, 0, 0)
			log.Size = Vector3.new(math.max(0.1, logLen), 2.6, 2.6)
			log.CFrame = cut
			local kf = LF * CFrame.new(knife.x, knife.y, 0)
			blade.CFrame = kf
			grip.CFrame = kf * CFrame.new(0, 1.6, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			for i = 1, N do
				local s = sl[i]
				if s.on then
					local cf = CFrame.lookAt(s.pos, s.pos + s.m) * CFrame.Angles(s.roll, 0, 0)
					cf = cf * CFrame.Angles(0, 0, s.flat * math.pi / 2)
					s.outer.CFrame = cf
					s.inner.CFrame = cf
					s.core.CFrame = cf
				end
			end
			return u.alive
		end, L)
		-- tre colpi di coltello: a ogni colpo il tronco si accorcia e nasce una fetta
		local function chop(i, at)
			S.seq({
				{ at, function()
					local x = 3 - i * 1.2
					knife.x = x
					S.anim(0.15, function(a)
						knife.y = 3 - 3 * a
					end, function()
						logLen = 6 - i * 1.2
						local s = sl[i]
						s.on = true
						s.outer.Transparency = 0
						s.inner.Transparency = 0
						s.core.Transparency = 0
						local start = A + side * x + UP * 1.3
						local lane = side * ((i - 2) * 6) - d * 1
						local mid = (start + P + UP * 1.3) / 2 + lane
						s.pos = start
						s.m = G.flatDir(start, mid)
						S.show("label", start + UP * 3, { tx = "ZAC!", c = STEEL, size = 0.7 })
						-- prima verso la sua strada, poi dritta sul nemico (curva morbida)
						local dur = 1.1 + (i - 1) * 0.2
						local last = start
						S.anim(dur, function(a)
							local q = (1 - a) * (1 - a) * start + 2 * (1 - a) * a * mid + a * a * (P + d * 2 + UP * 1.3)
							local mv = q - last
							if mv.Magnitude > 0.01 then
								s.m = Vector3.new(mv.X, 0, mv.Z).Unit
								s.roll = s.roll - mv.Magnitude / 1.3
							end
							s.pos = q
							last = q
						end, function()
							S.anim(0.25, function(a)
								s.flat = a
								s.pos = s.pos:Lerp(S.ground(s.pos) + UP * 0.4, a)
							end)
							S.fade(s.outer, 0.6)
							S.fade(s.inner, 0.6)
							S.fade(s.core, 0.6)
						end)
					end)
				end },
				{ at + 0.2, function()
					knife.y = 3
				end },
			})
		end
		S.say(blade, "ZAC! ZAC! ZAC!", STEEL, 0.8)
		chop(1, 0.1)
		chop(2, 0.35)
		chop(3, 0.6)
		S.warn(P, 4, 2, c)
		local function bump(at, dmg, tx, opts)
			G.after(at, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = tx, c = cW, size = 1 })
				S.hit(u, P, 4, dmg, opts)
			end, "tronchetto fetta")
		end
		-- ogni fetta passa sul nemico poco prima della fine della sua corsa
		bump(1.1, 4 * k, "TUM!", { knock = 10, fx = item.fx, bag = rec })
		bump(1.55, 4 * k, "TUM!", { knock = 12, fx = item.fx, bag = rec })
		bump(2.0, 7 * k, "TUUUM!", { knock = 24, up = 10, fx = item.fx, bag = rec })
		S.seq({
			{ 2.05, function()
				S.warn(P, 5, 0.6, SUGAR)
				S.show("smoke", P + UP * 8, { c = SUGAR, n = 6 })
				S.fade(log, 0.4)
				S.fade(blade, 0.4)
				S.fade(grip, 0.4)
			end },
			{ 2.65, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPOLVERATA!", c = SUGAR, size = 1.2 })
				S.fx("cloud", { c = SUGAR, pos = P + UP * 2, r = 5, time = 1 })
				S.hit(u, P, 5, 3 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "tronchetto natale")
		end,
	}
end
