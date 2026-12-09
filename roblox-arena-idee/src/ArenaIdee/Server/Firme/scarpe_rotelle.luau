-- SCARPE CON LE ROTELLE (stella Q, mount): sfrecci sui talloni lasciando la scia scivolosa, come sempre.
-- Ogni tanto pero' "CLIC!": la rotellina del tallone si sgancia e scappa via da sola lungo la striscia
-- accesa verso il nemico. Rotolando diventa sempre piu' grossa, "RUOTINA... RUOTONA!", travolge chi trova
-- e in fondo rimbalza in aria e torna rimpicciolendo al suo posto nel tallone: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BLUE = Color3.fromRGB(60, 110, 230)

	local function wheel(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SILVER
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		S.hold(me, 1.2)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local len = math.min(30, (P - A).Magnitude + 6)
		local B = A + d * len
		local L = 2.8
		local tyre = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.2, 1.2), color = cB, life = L })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.5, 0.5), color = cS, mat = "Metal", life = L })
		local st = { pos = A, r = 0.6, roll = 0 }
		S.loop(function(dt, tt)
			if not tyre.Parent then
				return false
			end
			local cf = S.face(st.pos + UP * st.r, d) * CFrame.Angles(-st.roll, 0, 0)
			tyre.Size = Vector3.new(0.4 + st.r * 0.4, st.r * 2, st.r * 2)
			tyre.CFrame = cf
			hub.Size = Vector3.new(tyre.Size.X + 0.1, st.r * 0.8, st.r * 0.8)
			hub.CFrame = cf
			return true
		end, L)
		S.say(model, "CLIC! LA RUOTINA!", cB, 0.6)
		S.part({ size = Vector3.new(3.5, 0.06, len), color = c, neon = true, transp = 0.55, life = 1.4, cf = S.face(A + d * (len / 2) + UP * 0.08, d) })
		S.warn(P, 3.5, 0.7, c)
		local seen = {}
		G.after(0.6, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", A + d * 6 + UP * 4, { tx = "RUOTINA...", c = cS, size = 0.8 })
			local last = st.pos
			S.anim(0.8, function(a)
				st.pos = A:Lerp(B, a)
				st.r = 0.6 + 1.6 * a
				st.roll = st.roll + 0.5
				if S.alive(rec) and me.alive then
					S.sweep(me, last + UP * st.r, st.pos + UP * st.r, st.r + 0.5, 9 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
				end
				last = st.pos
			end, function()
				S.show("label", B + UP * 6, { tx = "RUOTONA!", c = cB, size = 1.2 })
				S.show("smoke", B, { c = cS, n = 4 })
				local back = S.ground(me.pos)
				S.anim(0.6, function(a)
					st.pos = B:Lerp(back, a) + UP * (8 * 4 * a * (1 - a))
					st.r = 2.2 - 1.6 * a
					st.roll = st.roll - 0.4
				end, function()
					S.say(model, "CLIC!", cS, 0.5)
					S.fade(tyre, 0.2)
					S.fade(hub, 0.2)
				end)
			end)
		end, "scarpe_rotelle ruotina")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 28,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return wheel(me, t, rec)
				end,
			}
		end,
	}
end
