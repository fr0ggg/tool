-- CLAVICEMBALO (stella I, build): il clavicembalo che spara note eleganti resta. In piu' accanto a te si
-- apre un baule di legno scuro e ne esce una PENNA D'OCA gigante, il plettro che dentro pizzica le corde.
-- Vola dal nemico, gli si infila sotto i piedi e lo pizzica come una corda: "PLIN!", "PLAN!" (cerchio a
-- terra prima di ogni pizzico) e il terzo, piu' forte, "PLONK!", lo fa schizzare in aria. Poi la penna
-- torna a casa con un inchino e il coperchio si chiude: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(70, 40, 25)
	local GOLD = Color3.fromRGB(230, 185, 80)
	local WHITE = Color3.fromRGB(250, 248, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local C = S.ground(G.pos(u) - side * 3.5 + dir * 1.5)
			local F = S.face(C + UP * 0.7, dir)
			local box = S.part({ size = Vector3.new(2.4, 1.4, 3.6), cf = F, color = item.colors[1] or DARK, mat = "Wood", life = 3.6 })
			local lid = S.part({ size = Vector3.new(2.5, 0.2, 3.7), color = c, mat = "Wood", life = 3.6 })
			local shaft = S.part({ size = Vector3.new(0.25, 0.25, 6), color = Color3.fromRGB(200, 190, 160), life = 3.6 })
			local vane = S.part({ size = Vector3.new(0.12, 1.6, 3.6), color = WHITE, mat = "Fabric", life = 3.6 })
			local st = { lid = 0, tip = C + UP * 1, butt = C + UP * 1 + dir * 0.1 + side * 0.1 }
			S.loop(function()
				if not box.Parent then
					return false
				end
				lid.CFrame = F * CFrame.new(0, 0.8, 1.8) * CFrame.Angles(math.rad(st.lid), 0, 0) * CFrame.new(0, 0, -1.8)
				local cf = CFrame.lookAt(st.butt, st.tip)
				local len = math.max(0.5, (st.tip - st.butt).Magnitude)
				shaft.Size = Vector3.new(0.25, 0.25, len)
				shaft.CFrame = cf * CFrame.new(0, 0, -len / 2)
				vane.CFrame = cf * CFrame.new(0, 0.4, -1.6)
				return true
			end, 3.6)
			local function lidTo(deg, t)
				local from = st.lid
				S.anim(t, function(a)
					st.lid = from + (deg - from) * S.ease.out(a)
				end)
			end
			-- la penna va da dov'e' fino a punta/coda nuove
			local function move(tip, butt, t, done)
				local t0, b0 = st.tip, st.butt
				S.anim(t, function(a)
					local e = S.ease.inOut(a)
					st.tip = t0:Lerp(tip, e)
					st.butt = b0:Lerp(butt, e)
				end, done)
			end
			local P, d, sd
			local function pluck(n, word, dmg, up)
				if not (P and S.alive(rec) and u.alive) then
					return
				end
				local under = P - UP * 0.4 - d * 0.6
				move(under, under + sd * 5 + UP * 2.5, 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					move(P + UP * 4 + d * 1.5, P + sd * 4 + UP * 6, 0.18)
					S.show("label", P + UP * 6, { tx = word, c = c, size = 0.8 + n * 0.25 })
					S.show("glyphs", P + UP * 2, { tx = "♪", c = c, n = 2 + n * 2, mode = "burst", dur = 0.5 })
					S.hit(u, P, 4.5, dmg * k, { knock = 4 * n, up = up, stun = n == 3 and 0.6 or nil, fx = item.fx, bag = rec })
				end)
			end
			S.seq({
				{ 0.1, function()
					lidTo(100, 0.35)
					S.say(box, "UN MINUETTO!", c, 0.9)
					move(C + UP * 5 + dir * 1, C + UP * 3 - dir * 2, 0.35)
				end },
				{ 0.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (C + dir * 14))
					d = G.flatDir(C, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					sd = Vector3.new(-d.Z, 0, d.X)
					S.warn(P, 4.5, 0.8, c)
					move(P + UP * 4 + d * 1.5, P + sd * 4 + UP * 6, 0.45)
				end },
				{ 1.05, function()
					pluck(1, "PLIN!", 3, 12)
					if P then
						S.warn(P, 4.5, 1.6, GOLD)
					end
				end },
				{ 1.6, function()
					pluck(2, "PLAN!", 3, 16)
				end },
				{ 2.2, function()
					pluck(3, "PLONK!", 9, 30)
				end },
				-- inchino, ritorno e coperchio che sbatte
				{ 2.7, function()
					move(C + UP * 1, C + UP * 1.2 - dir * 0.5, 0.45, function()
						lidTo(0, 0.12)
						S.show("label", C + UP * 3, { tx = "CLAC!", c = c, size = 0.9 })
					end)
				end },
				{ 3.25, function()
					S.fade(box, 0.3)
					S.fade(lid, 0.3)
					S.fade(shaft, 0.3)
					S.fade(vane, 0.3)
				end },
			})
		end,
	}
end
