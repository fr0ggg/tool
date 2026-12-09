-- FUNGHETTO AMBULANTE (stella J, summon): i funghetti corrono e scoppiano in spore come sempre. Ma ogni
-- tanto uno si ferma: "HOP! HOP! HOP!", tre cuginetti gli saltano in testa e fanno la TORRE. La torre
-- traballa ("OHI OHI OHI..."), a terra si accendono la striscia dove cadra' e un cerchio alla base, poi
-- "CROLLOOO!": crolla lunga distesa sul nemico, i cappelli scoppiano in spore e uno sbuffo spazza la base.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(245, 235, 215)
	local CAP = Color3.fromRGB(240, 120, 40)

	local function tower(me, t, rec)
		if me.torre or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local capC = item.colors[1] or CAP
		local c = G.fxColor(item.fx, capC)
		me.torre = true
		S.hold(me, 2.3)
		local B = S.ground(me.pos)
		local d = G.flatDir(B, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local axis = UP:Cross(d).Unit
		local base = S.height(me.model)
		local N = 3
		local shrooms = {}
		for i = 1, N do
			shrooms[i] = {
				stem = S.part({ shape = "Cylinder", size = Vector3.new(2, 1, 1), color = item.colors[2] or STEM, life = 2.6, transp = 1 }),
				cap = S.part({ shape = "Ball", size = Vector3.new(2.8, 1.4, 2.8), color = capC, life = 2.6, transp = 1 }),
				h = base + (i - 1) * 3,
			}
		end
		local st = { ang = 0, wob = 0, shown = 0 }
		local function draw()
			local rot = CFrame.new(B) * CFrame.fromAxisAngle(axis, st.ang + math.sin(G.now() * 14) * st.wob)
			for i = 1, st.shown do
				local m = shrooms[i]
				if m.stem.Parent then
					m.stem.CFrame = rot * CFrame.new(0, m.h + 1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					m.cap.CFrame = rot * CFrame.new(0, m.h + 2.2, 0)
				end
			end
		end
		S.say(me.model, "CUGINI, TORRE!", c, 0.7)
		-- i funghetti saltano in cima uno alla volta
		for i = 1, N do
			G.after(0.15 + (i - 1) * 0.2, function()
				local m = shrooms[i]
				if not (me.alive and m.stem.Parent) then
					return
				end
				m.stem.Transparency = 0
				m.cap.Transparency = 0
				st.shown = i
				S.show("label", B + UP * (m.h + 3), { tx = "HOP!", c = capC, size = 0.7 })
			end, "funghetto")
		end
		local len = base + N * 3 + 1
		S.loop(function()
			if not (me.alive and shrooms[1].stem.Parent) or st.ang >= math.pi / 2 then
				return false
			end
			draw()
			return true
		end, 2.4)
		G.after(0.8, function()
			if not me.alive then
				return
			end
			st.wob = 0.12
			S.say(B + UP * (len + 1), "OHI OHI OHI...", c, 0.8)
			S.warn(B, 5, 1.2, c)
			S.part({ size = Vector3.new(2.6, 0.1, len), color = c, neon = true, transp = 0.5, life = 1.2, cf = CFrame.lookAt(B + d * (len / 2) + UP * 0.08, B + d * len + UP * 0.08) })
		end, "funghetto")
		G.after(1.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			st.wob = 0
			S.show("label", B + d * (len / 2) + UP * 5, { tx = "CROLLOOO!", c = c, size = 1.2 })
			S.anim(0.3, function(a)
				st.ang = (math.pi / 2) * a * a
				draw()
			end, function()
				st.ang = math.pi / 2
				S.fx("thud", { pos = B + d * (len / 2), r = 4 })
				-- la torre lunga distesa, poi lo sbuffo di spore attorno ai piedi del funghetto
				local seen = {}
				S.sweep(me, B + d * 1.5, B + d * len, 1.6, 6 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
				S.hit(me, B, 5, 4 * k, { knock = 8, skip = seen, fx = item.fx, bag = rec })
				S.show("ring", B + UP * 0.3, { c = c, r = 5, dur = 0.4 })
				for i = 1, N do
					local m = shrooms[i]
					local q = B + d * (m.h + 2.2)
					S.fx("poof", { c = c, pos = q, r = 2.5 })
					S.remove(m.stem)
					S.remove(m.cap)
				end
				S.show("smoke", B + d * (len / 2), { c = c, n = 8, r = 3 })
				me.torre = nil
			end)
		end, "funghetto")
		G.after(2.4, function()
			me.torre = nil
		end, "funghetto")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.torreN = (rec.torreN or 0) + 1
			u.special = {
				every = 6,
				range = 10,
				pause = 2.2,
				next = G.now() + 0.3 + (rec.torreN - 1) * 2.5,
				fn = function(me, target)
					return tower(me, target, rec)
				end,
			}
		end,
	}
end
