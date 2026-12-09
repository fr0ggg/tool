-- POLLO DI GOMMA (stella E, arma): i colpi normali restano, ma ogni colpo il pollo strilla piu'
-- forte: "squik", "SQUAK!", "SQUAAAK!!" con scritte sempre piu' grandi. Al quarto colpo lo lanci
-- avanti: il pollo resta sospeso, si gonfia come un pallone (il cerchio giallo a terra e' l'avviso)
-- e lancia un urlo enorme che si allarga in anelli gialli stordendo chi e' vicino. Poi si sgonfia
-- con un fischio e vola via girando come un palloncino bucato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 225, 40)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local WORDS = { "squik", "SQUAK!", "SQUAAAK!!" }

	local function scream(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = item.colors[1] or YELLOW
		local c2 = item.colors[2] or ORANGE
		local dir = S.dir(u, ps.aim)
		local at = S.ground(G.pos(u) + dir * 6)
		local R = 8.5 * math.clamp((item.size or 0.5) * 2, 0.8, 1.4)
		local chick = S.prop("bird", "chicken", { c, c2 }, 1.6)
		S.remove(chick, 3)
		S.fly(chick, G.pos(u) + UP, at + UP * 3, 0.3, 2)
		S.warn(at, R, 0.7, c)
		S.say(at + UP * 5, "...", c, 0.6)
		G.after(0.3, function()
			if chick.Parent then
				S.place(chick, S.face(at + UP * 3, -dir))
				S.grow(chick, 1, 2.4, 0.4)
				S.show("count", at + UP * 6, { n = 1, tx = "!", c = c })
			end
		end, "pollo gonfia")
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.show("label", at + UP * 7, { tx = "SQUAAAAAAAAK!!!", c = c2, size = 1.6 })
			for i = 0, 2 do
				G.after(i * 0.12, function()
					S.show("ring", at + UP * 1.5, { c = (i == 1) and c2 or c, r = R })
				end, "pollo anello")
			end
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = c, neon = true, transp = 0.3, life = 0.6,
				cf = CFrame.new(at + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2) })
			S.anim(0.5, function(a)
				if ring.Parent then
					ring.Size = Vector3.new(0.2, 2 + a * R * 2, 2 + a * R * 2)
					ring.Transparency = 0.3 + a * 0.7
				end
			end)
			S.shake(at, 0.8)
			S.hit(u, at, R, 5 * k, { knock = 22, stun = 1, fx = item.fx, bag = w })
			-- si sgonfia e vola via
			if chick.Parent then
				S.say(chick, "PFFFFF...", c, 0.8)
				S.fly(chick, at + UP * 3, at + UP * 4 + Vector3.new(math.random(-8, 8), 6, math.random(-8, 8)), 1, 3, function()
					S.remove(chick)
				end, 4)
				S.grow(chick, 2.4, 0.8, 0.9)
			end
		end, "pollo urlo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			local lv = ((w.n or 1) - 1) % 4 + 1
			if lv < 4 then
				S.show("label", G.pos(u) + UP * (3.5 + lv * 0.4), { tx = WORDS[lv], c = item.colors[1] or YELLOW, size = 0.6 + lv * 0.25 })
				S.show("glyphs", u, { tx = "!", c = YELLOW, n = lv * 2, dur = 0.5 })
				return
			end
			scream(ps, item, w)
		end,
	}
end
