-- DODO (stella H, evocazione): i dodo mordono goffi come sempre. Ogni tanto uno si ferma e si mette a
-- beccare sassolini da terra, "GNAM... GNAM... GNAM!", e la pancia gli si gonfia come un pallone. Poi
-- guarda il nemico (cerchio a terra), trattiene il fiato e "PTUI!": sputa tre sassi ad arco che gli
-- piovono in testa uno dopo l'altro. Alla fine resta li' confuso con i punti di domanda: "...ERA CIBO?"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 140)

	local function pebbles(me, t, rec)
		if me.gulp or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(240, 200, 60))
		me.gulp = true
		S.hold(me, 2.7)
		local hgt = S.height(me.model)
		local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = item.colors[1] or STONE, life = 2.9 })
		local st = { b = 0.8 }
		S.loop(function(dt, tt)
			if not (belly.Parent and me.alive and me.model.Parent) or tt > 2.8 then
				return false
			end
			local s = st.b * hgt * 0.45
			local f = me.facing or Vector3.new(0, 0, -1)
			belly.Size = Vector3.new(s, s, s)
			belly.CFrame = CFrame.new(S.ground(G.pos(me)) + UP * (hgt * 0.35) + f * (hgt * 0.15))
			return true
		end, 3)
		-- becca tre sassolini
		for i = 1, 3 do
			G.after((i - 1) * 0.3, function()
				if not (me.alive and me.model.Parent) then
					return
				end
				local feet = S.ground(G.pos(me) + (me.facing or Vector3.new(0, 0, -1)) * 2 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5))
				local p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = STONE, mat = "Slate", life = 0.5, cf = CFrame.new(feet + UP * 0.25) })
				S.pose(me.model, "Head", CFrame.Angles(math.rad(-40), 0, 0), 0.1)
				S.fly(p, p.Position, G.pos(me) + UP * hgt * 0.7, 0.25, 0.5)
				S.say(me.model, i < 3 and "GNAM..." or "GNAM!", c, 0.3)
				G.after(0.18, function()
					S.pose(me.model, "Head", CFrame.new(), 0.1)
					st.b = st.b + 0.25
				end, "dodo")
			end, "dodo")
		end
		local function spit(i)
			if not (S.alive(rec) and me.alive and t.alive and me.model.Parent) then
				return
			end
			-- ogni sasso ha il suo cerchio, fermo da quando compare
			local P = S.ground(G.pos(t))
			local r = 3 + i * 0.5
			S.warn(P, r, 0.6, c)
			S.show("label", G.pos(me) + UP * (hgt + 2), { tx = "PTUI!", c = c, size = 0.7 + i * 0.15 })
			st.b = 1.6 - i * 0.25
			local rock = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (0.8 + i * 0.35), color = STONE, mat = "Slate", life = 1.4 })
			S.fly(rock, G.pos(me) + UP * hgt * 0.7, P + UP * 0.6, 0.55, 6, function()
				if not S.alive(rec) then
					return
				end
				S.fx("thud", { pos = P, r = 1.5 })
				S.show("label", P + UP * 4, { tx = "TOC!", c = STONE, size = 0.6 + i * 0.1 })
				S.hit(me, P, r, 4 * k, { knock = 6 + i * 4, up = i == 3 and 12 or 0, stun = 0.3, fx = item.fx, bag = rec })
				S.fade(rock, 0.4)
			end, 2)
		end
		S.seq({
			-- trattiene il fiato
			{ 0.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(me.model, "MMMF!", c, 0.6)
				S.anim(0.3, function(a)
					st.b = 1.55 + math.sin(a * 30) * 0.08
				end)
			end },
			-- PTUI! PTUI! PTUI!
			{ 1.25, function() spit(1) end },
			{ 1.6, function() spit(2) end },
			{ 1.95, function() spit(3) end },
			-- confuso
			{ 2.7, function()
				if me.model and me.model.Parent then
					S.show("glyphs", me.model, { tx = "???", c = c, n = 5 })
					S.say(me.model, "...ERA CIBO?", c, 0.9)
				end
				S.fade(belly, 0.3)
				me.gulp = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.dodoN = (rec.dodoN or 0) + 1
			u.special = {
				every = 8,
				range = 28,
				pause = 1,
				next = G.now() + 0.3 + (rec.dodoN - 1) * 2.5,
				fn = function(me, t)
					return pebbles(me, t, rec)
				end,
			}
		end,
	}
end
