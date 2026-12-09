-- TOPOLINO A CARICA (stella O, summon): i quattro topolini di latta corrono e fanno pop come sempre.
-- Appena escono, pero', il primo si ferma e si gira la chiavetta da solo, "CRIC CRIC CRIC!", tanto che
-- la chiavetta diventa un'ELICA: dalla schiena decolla un topino di latta appeso alla chiavetta che gira,
-- "VOLO!", e va a fermarsi sopra il nemico (il cerchio a terra e' l'avviso). Poi l'elica si scarica,
-- "...tic", e il topino gli casca in testa: "PLONK!", e scoppia in una pioggia di rotelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(230, 190, 70)
	local TIN = Color3.fromRGB(190, 195, 205)

	local function fly(rec)
		local owner = S.owner(rec)
		local me = rec.units and rec.units[1]
		if not (me and me.alive and me.model and me.model.Parent) then
			me = owner
		end
		local t = me and me.alive and S.enemy(me, 55)
		if not (t and owner and owner.alive and me.model) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cT = item.colors[1] or TIN
		local c = G.fxColor(item.fx, BRASS)
		local L = 3
		if me ~= owner then
			S.hold(me, 0.5)
		end
		S.say(me.model, "CRIC CRIC CRIC!", BRASS, 0.6)
		local ok, mini = pcall(S.model, item, { height = 1.1 })
		if not ok or not mini then
			mini = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1.4), color = cT, mat = "Metal" })
		end
		S.remove(mini, L)
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.2, 0.2), color = BRASS, mat = "Metal", life = L })
		local blade = S.part({ size = Vector3.new(2.6, 0.12, 0.5), color = BRASS, mat = "Metal", life = L })
		local st = { pos = G.pos(me) + UP * 1.2, spin = 6, wob = 0 }
		S.loop(function(dt, tt)
			if not blade.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(math.sin(tt * 9) * st.wob, 0, math.cos(tt * 7) * st.wob)
			S.place(mini, cf)
			stem.CFrame = cf * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			blade.CFrame = cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, tt * st.spin, 0)
			return true
		end, L)
		local P = S.ground(G.pos(t))
		G.after(0.35, function()
			if not (owner.alive and blade.Parent) then
				return
			end
			st.spin = 40
			st.wob = 0.15
			S.say(blade, "VOLO!", BRASS, 0.5)
			S.show("smoke", st.pos, { c = TIN, n = 4 })
			local from = st.pos
			S.anim(0.5, function(a)
				-- se il bersaglio e' gia' caduto, l'elica cerca il nemico piu' vicino
				if not t.alive then
					t = S.enemy(owner, 60) or t
				end
				if t.alive then
					P = S.ground(G.pos(t))
				end
				if P then
					st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				end
			end, function()
				if not (P and owner.alive) then
					return
				end
				-- da qui il cerchio resta fermo: l'elica rallenta e il topino trema
				S.warn(P, 3.2, 0.6, c)
				S.say(P + UP * 12, "...tic... tic...", TIN, 0.6)
				S.anim(0.6, function(a)
					st.spin = 40 * (1 - a) + 4
					st.wob = 0.15 + a * 0.3
				end)
			end)
		end, "topolino decolla")
		G.after(1.45, function()
			if not (P and owner.alive and blade.Parent) then
				return
			end
			-- se i topolini sono gia' scoppiati tutti, il colpo e' del padrone
			local src = (me.alive and me) or owner
			st.wob = 0
			local from = st.pos
			S.anim(0.15, function(a)
				st.pos = from:Lerp(P + UP * 1, a * a)
			end, function()
				S.show("label", P + UP * 5, { tx = "PLONK!", c = cT, size = 1.2 })
				S.hit(src, P, 3.2, 8 * k, { knock = 8, up = 6, stun = 0.6, fx = item.fx, bag = rec })
				S.fx("pop", { c = BRASS, pos = P + UP, r = 3 })
				S.show("props", P + UP * 1.5, { mode = "cyl", c = BRASS, c2 = cT, n = 10, size = 0.5 })
				S.fly(blade, blade.Position, P + Vector3.new(4, 0.3, 3), 0.6, 6, nil, 3)
				S.fade(mini, 0.3)
				S.fade(stem, 0.3)
				S.fade(blade, 0.9)
			end)
		end, "topolino plonk")
	end

	return {
		onSpawn = function(rec)
			G.after(0.1, function()
				fly(rec)
			end, "topolino elica")
		end,
	}
end
