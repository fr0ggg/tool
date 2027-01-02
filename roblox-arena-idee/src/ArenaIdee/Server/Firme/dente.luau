-- DENTE (stella R, summon): i due dentoni saltellanti che mordono le caviglie restano. Ogni tanto pero' un
-- dentino da latte dondola: "DONDOLO... DONDOLO!". Allora dietro al nemico spunta una PORTA e un filo
-- rosso va dal dentino alla maniglia, passando proprio sopra il nemico (il cerchio e' l'avviso). "AL TRE!
-- UNO... DUE..." "SBAM!": la porta sbatte e il dentino schizza lungo il filo come una fionda, travolge il
-- nemico e rimbalza sulla porta, "TOC!". Si rialza tutto contento: "NON DONDOLA PIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 110, 60)
	local KNOB = Color3.fromRGB(255, 210, 60)
	local THREAD = Color3.fromRGB(230, 40, 60)

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			return
		end
		p.Size = Vector3.new(v.Magnitude, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function yank(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 160, 190))
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			return false
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		S.hold(me, 2.6)
		local L = 2.7
		local D = P + d * 4.5
		local panel = S.part({ size = Vector3.new(3.4, 6, 0.4), color = WOOD, mat = "Wood", life = L })
		local frame = S.part({ size = Vector3.new(0.5, 6.6, 0.6), color = Color3.fromRGB(110, 70, 40), life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = KNOB, life = L })
		local thread = S.part({ size = Vector3.new(1, 0.12, 0.12), color = THREAD, life = L })
		local hinge = D + side * 1.7
		frame.CFrame = CFrame.new(hinge + UP * 3.3)
		local st = { open = 1.3, rise = -6, fly = false, tied = true }
		S.loop(function()
			if not panel.Parent then
				return false
			end
			-- l'anta gira attorno al cardine (open = angolo)
			local f = CFrame.lookAt(hinge, hinge - side) * CFrame.Angles(0, st.open, 0)
			local base = f + UP * (3 + st.rise)
			panel.CFrame = base * CFrame.new(0, 0, -1.7) * CFrame.Angles(0, math.pi / 2, 0)
			local kp = (base * CFrame.new(0, 0, -3)).Position + (-d) * 0.35
			knob.CFrame = CFrame.new(kp)
			frame.CFrame = CFrame.new(hinge + UP * (3.3 + st.rise))
			if st.tied and me.alive then
				rod(thread, me.pos + UP * ((me.hover or 0) + S.height(model) * 0.5), kp, 0.12)
			else
				thread.Transparency = 1
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = -6 * (1 - a)
		end)
		S.say(model, "DONDOLO... DONDOLO!", c, 0.7)
		S.warn(P, 3.5, 1.25, THREAD)
		S.seq({
			{ 0.45, function()
				S.say(P + UP * 7, "AL TRE! UNO...", Color3.new(1, 1, 1), 0.4)
			end },
			{ 0.85, function()
				S.say(P + UP * 7, "DUE...", Color3.new(1, 1, 1), 0.35)
			end },
			{ 1.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.open = 1.3 * (1 - a)
				end)
				S.show("label", D + UP * 7, { tx = "SBAM!", c = KNOB, size = 1.3 })
				-- il dentino schizza lungo il filo fino alla porta
				local seen = {}
				local from = me.pos
				local to = D - d * 1.2
				local prev = from
				S.anim(0.25, function(a)
					if not me.alive then
						return
					end
					local now = from:Lerp(to, a)
					me.pos = now
					S.sweep(me, prev, now, 2.5, 8 * k, { knock = 30, up = 8, stun = 0.5, fx = item.fx, bag = rec }, seen)
					prev = now
				end)
			end },
			{ 1.55, function()
				st.tied = false
				if not me.alive then
					return
				end
				S.show("label", D + UP * 4, { tx = "TOC!", c = Color3.new(1, 1, 1), size = 1.1 })
				S.fx("pop", { c = c, pos = D + UP * 2, r = 2 })
				S.show("glyphs", D + UP * 4, { tx = "*", c = KNOB, n = 5, mode = "orbit" })
				local from = me.pos
				local back = from - d * 3
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(back, a))
						me.hover = 3 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = 0
				end)
			end },
			{ 2.0, function()
				if me.alive and model.Parent then
					S.say(model, "NON DONDOLA PIU'!", c, 0.7)
				end
				S.show("sparkle", G.pos(me) + UP * 3, { c = Color3.new(1, 1, 1), n = 8 })
				S.anim(0.4, function(a)
					st.rise = -6 * a
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return yank(me, t, rec)
				end,
			}
		end,
	}
end
