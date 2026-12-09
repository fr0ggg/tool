-- SASSO DOMESTICO (stella O, summon): il tuo sasso con gli occhietti ballerini, lentissimo ma durissimo,
-- come sempre. Ogni tanto pero' gli lanci il bastoncino: "RIPORTA!". Il bastoncino atterra vicino al
-- nemico (il cerchio e' l'avviso) e il sasso... non si muove: "...". Gli occhietti tremano, poi "!": il
-- sasso piu' pigro del mondo fa un salto enorme e piomba sul bastoncino, "BONK!", schiacciando chi c'e'.
-- Torna fiero col bastoncino in testa: "BRAVO SASSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function eyesFor(u, rec)
		local L = math.max(1, (rec.expires or (G.now() + 25)) - G.now())
		local wl = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.4), color = WHITE, life = L })
		local wr = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.4), color = WHITE, life = L })
		local pl = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.2), color = BLACK, life = L })
		local pr = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.2), color = BLACK, life = L })
		u.googly = 0.1
		S.loop(function(dt, t)
			local m = u.model
			if not (u.alive and m and m.Parent and wl.Parent and S.alive(rec)) then
				S.remove(wl)
				S.remove(wr)
				S.remove(pl)
				S.remove(pr)
				return false
			end
			local h = S.height(m)
			local r = u.radius or (h * 0.5)
			local f = u.facing or Vector3.new(0, 0, -1)
			f = Vector3.new(f.X, 0, f.Z)
			if f.Magnitude < 0.1 then
				f = Vector3.new(0, 0, -1)
			end
			local p = G.pos(u) + UP * (u.hover or 0)
			local base = CFrame.lookAt(p, p + f.Unit)
			local j = u.googly or 0.1
			local eL = base * CFrame.new(-0.4, h * 0.6, -r * 0.85)
			local eR = base * CFrame.new(0.4, h * 0.6, -r * 0.85)
			wl.CFrame = eL
			wr.CFrame = eR
			pl.CFrame = eL * CFrame.new(math.sin(t * 13) * 0.2 * j * 3, math.cos(t * 11) * 0.2 * j * 3 - 0.1, -0.15)
			pr.CFrame = eR * CFrame.new(math.cos(t * 12) * 0.2 * j * 3, math.sin(t * 14) * 0.2 * j * 3 - 0.1, -0.15)
			return true
		end, L)
	end

	local function fetch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or Color3.fromRGB(140, 140, 135)
		local c = G.fxColor(item.fx, WOOD)
		S.hold(me, 2.8)
		local owner = S.owner(rec)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local L = 3
		local stick = S.part({ size = Vector3.new(0.35, 0.35, 3), color = WOOD, mat = "Wood", life = L })
		local st = { pos = (owner and owner.alive) and (G.pos(owner) + UP * 3) or (A + UP * 3), spin = 0, ride = false }
		S.loop(function(dt)
			if not stick.Parent then
				return false
			end
			if st.ride and me.alive then
				st.pos = me.pos + UP * ((me.hover or 0) + S.height(model) + 0.3)
				stick.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			else
				st.spin = st.spin + (dt or 0.03) * 10
				stick.CFrame = CFrame.new(st.pos) * CFrame.Angles(st.spin, 0.5, 0)
			end
			return true
		end, L)
		S.say((owner and owner.alive and owner.model) or model, "RIPORTA!", WOOD, 0.7)
		S.warn(P, 4.5, 1.65, c)
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P + UP * 0.3, a) + UP * (8 * 4 * a * (1 - a))
		end, function()
			st.spin = 0
			stick.CFrame = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0.5, 0)
		end)
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(model, "...", cS, 0.5)
				me.googly = 0.6
			end },
			{ 1.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", G.pos(me) + UP * (S.height(model) + 2), { tx = "!", c = Color3.fromRGB(255, 220, 60), size = 1.3 })
				me.googly = 1
				local h0 = (me.heldBy and me.heldBy.hover) or 0
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(A:Lerp(P, a))
						me.hover = h0 + 10 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = h0
				end)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				me.googly = 0.1
				st.ride = true
				S.show("label", P + UP * 6, { tx = "BONK!", c = cS, size = 1.4 })
				S.fx("quake", { pos = P, r = 4.5 })
				S.show("props", P + UP, { mode = "cube", c = cS, c2 = WOOD, n = 8, size = 0.5 })
				S.shake(P, 0.6)
				S.hit(me, P, 4.5, 11 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.3, function()
				if owner and owner.alive and owner.model then
					S.say(owner.model, "BRAVO SASSO!", cS, 0.6)
				end
				S.show("sparkle", G.pos(me) + UP * 3, { c = Color3.fromRGB(255, 230, 90), n = 8 })
			end },
			{ 2.8, function()
				S.fade(stick, 0.2)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			eyesFor(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return fetch(me, t, rec)
				end,
			}
		end,
	}
end
