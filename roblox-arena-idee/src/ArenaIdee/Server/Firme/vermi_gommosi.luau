-- VERMI GOMMOSI (stella L, summon): i sei vermetti di gelatina che si appiccicano restano. Ogni tanto uno
-- grida "TUTTI SOTTO!" e si tuffa nel prato come un lombrico vero: tre monticelli di terra corrono verso il
-- nemico (il cerchio e' l'avviso) e sotto di lui spuntano di colpo tre VERMONI GOMMOSI altissimi e
-- tremolanti, "SORPRESA!", che lo lanciano in aria. Poi si afflosciano tutti insieme, "SPLAT GOMMOSO!",
-- e lo lasciano appiccicato in una nuvola di zucchero frizzante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 55)
	local BLACK = Color3.fromRGB(20, 20, 20)

	-- un vermone: base B, direzione verso l'esterno o, altezza h, inclinazione tilt
	local function place(w, h, tilt)
		local axis = UP:Cross(w.o)
		local cf = CFrame.new(w.B) * CFrame.fromAxisAngle(axis, tilt)
		local hh = math.max(0.1, h)
		w.s1.Size = Vector3.new(hh / 2, 1.3, 1.3)
		w.s2.Size = Vector3.new(hh / 2, 1.2, 1.2)
		w.s1.CFrame = cf * CFrame.new(0, hh * 0.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
		w.s2.CFrame = cf * CFrame.new(0, hh * 0.75, 0) * CFrame.Angles(0, 0, math.pi / 2)
		local head = cf * CFrame.new(0, hh + 0.5, 0)
		w.hd.CFrame = head
		local side = axis.Magnitude > 0.01 and axis.Unit or Vector3.new(1, 0, 0)
		w.e1.CFrame = CFrame.new(head.Position - w.o * 0.6 + side * 0.3 + UP * 0.15)
		w.e2.CFrame = CFrame.new(head.Position - w.o * 0.6 - side * 0.3 + UP * 0.15)
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(90, 255, 120)
		local c2 = item.colors[2] or Color3.fromRGB(255, 110, 200)
		local c3 = item.colors[3] or Color3.fromRGB(255, 230, 80)
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(target))
		local O = S.ground(me.pos)
		local L = 3.8
		S.hold(me, 2.4)
		S.say(me.model, "TUTTI SOTTO!", c1, 0.8)
		S.fx("pit", { pos = O, r = 1.5 })
		S.warn(P, 4, 1.35, c)
		local worms = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3 + 0.3
			local o = Vector3.new(math.cos(a), 0, math.sin(a))
			local start = S.ground(O + o * 2)
			local mound = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.6), color = DIRT, mat = "Sand", life = 1.4, cf = CFrame.new(start) })
			S.anim(1.2, function(t)
				if mound.Parent then
					local p = start:Lerp(P + o * 1.3, t) + Vector3.new(-o.Z, 0, o.X) * math.sin(t * 9) * 0.6
					mound.CFrame = CFrame.new(S.ground(p) + UP * 0.2)
				end
			end)
			local cA = (i == 2) and c2 or c1
			local cB = (i == 2) and c3 or c2
			worms[i] = {
				B = S.ground(P + o * 1.3), o = o,
				s1 = S.part({ shape = "Cylinder", color = cA, mat = "Glass", transp = 0.15, life = L }),
				s2 = S.part({ shape = "Cylinder", color = cB, mat = "Glass", transp = 0.15, life = L }),
				hd = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cB, mat = "Glass", transp = 0.15, life = L }),
				e1 = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L }),
				e2 = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L }),
			}
			place(worms[i], 0.1, 0)
			for _, p in ipairs({ worms[i].s1, worms[i].s2, worms[i].hd, worms[i].e1, worms[i].e2 }) do
				p.CFrame = p.CFrame - UP * 4
			end
		end
		G.after(1.35, function()
			if not S.alive(rec) then
				return
			end
			S.fx("uproot", { pos = P, r = 3 })
			S.anim(1.25, function(t)
				for i = 1, 3 do
					local h = 7 * S.ease.back(math.min(1, t * 4))
					place(worms[i], h, math.sin(t * 14 + i) * 0.18 * (1 - t))
				end
			end)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 9, { tx = "SORPRESA!", c = c3, size = 1.2 })
			S.hit(u, P, 4, 5 * k, { up = 16, knock = 4, fx = item.fx, bag = rec })
		end, "vermi su")
		G.after(2.1, function()
			if S.alive(rec) then
				S.warn(P, 5, 0.65, c)
			end
		end, "vermi avviso")
		G.after(2.75, function()
			if not S.alive(rec) then
				return
			end
			S.anim(0.35, function(t)
				for i = 1, 3 do
					place(worms[i], 7, S.ease.out(t) * 1.45)
				end
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAT GOMMOSO!", c = c1, size = 1.1 })
				S.show("sparkle", P + UP * 2, { c = c3, n = 14 })
				S.fx("thud", { pos = P, r = 5 })
				local n, list = S.hit(u, P, 5, 4 * k, { knock = 14, slow = 1.5, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "sticky", 2)
				end
				for i = 1, 3 do
					local w = worms[i]
					for _, p in ipairs({ w.s1, w.s2, w.hd, w.e1, w.e2 }) do
						S.fade(p, 0.5)
					end
				end
			end)
		end, "vermi splat")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.vgN = (rec.vgN or 0) + 1
			if rec.vgN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
