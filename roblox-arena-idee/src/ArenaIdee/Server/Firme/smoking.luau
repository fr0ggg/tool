-- SMOKING (stella Q, buff): la giacca elegante che fa colpire fortissimo senza stropicciarsi resta. In piu'
-- un GUANTO BIANCO gigante ti raddrizza il papillon storto ("UN ATTIMO...") e poi nota un granello di polvere
-- sulla tua spalla: "TSK!", lo fa schizzare via con un colpetto del dito. Il granello vola verso il nemico
-- gonfiandosi come una palla di polvere grigia (il cerchio avvisa): "PUFF!", e nella nuvola lui starnutisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 32)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local DUST = Color3.fromRGB(150, 145, 140)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or BLACK
		local c2 = item.colors[2] or WHITE
		local cd = G.fxColor(item.fx, DUST)
		local L = 2.4
		local knot = S.part({ size = Vector3.new(0.4, 0.4, 0.3), color = c1, mat = "Fabric", life = L })
		local bl = S.part({ size = Vector3.new(0.8, 0.6, 0.2), color = c1, mat = "Fabric", life = L })
		local br = S.part({ size = Vector3.new(0.8, 0.6, 0.2), color = c1, mat = "Fabric", life = L })
		local glove = S.part({ size = Vector3.new(1.3, 1.5, 0.6) * sz, color = c2, mat = "Fabric", life = L })
		local finger = S.part({ size = Vector3.new(0.35, 1, 0.35) * sz, color = c2, mat = "Fabric", life = L })
		local st = { tilt = 0.7, gp = Vector3.new(3, 2, -3), flick = 0 }
		S.loop(function()
			if not (knot.Parent and u.alive and u.root) then
				return false
			end
			local r = u.root.CFrame
			local n = r * CFrame.new(0, 1.1, -0.8) * CFrame.Angles(0, 0, st.tilt)
			knot.CFrame = n
			bl.CFrame = n * CFrame.new(-0.45, 0, 0) * CFrame.Angles(0, 0, 0.35)
			br.CFrame = n * CFrame.new(0.45, 0, 0) * CFrame.Angles(0, 0, -0.35)
			local g = r * CFrame.new(st.gp)
			glove.CFrame = g
			finger.CFrame = g * CFrame.new(-0.4 * sz, 0.9 * sz, 0) * CFrame.Angles(0, 0, 0.5 + st.flick * 1.2) * CFrame.new(0, 0.4 * sz, 0)
			return true
		end, L)
		S.say(u.root, "UN ATTIMO...", c2, 0.8)
		S.anim(0.35, function(a)
			st.gp = Vector3.new(3, 2, -3):Lerp(Vector3.new(0.9, 1.1, -1.4), S.ease.out(a))
		end, function()
			S.anim(0.3, function(a)
				st.tilt = 0.7 * (1 - a)
			end)
		end)
		S.seq({
			{ 0.7, function()
				S.anim(0.25, function(a)
					st.gp = Vector3.new(0.9, 1.1, -1.4):Lerp(Vector3.new(1.6, 2.3, 0), a)
				end)
			end },
			{ 0.95, function()
				if not (u.alive and u.root and e.alive) then
					return
				end
				S.say(u.root, "TSK!", c2, 0.6)
				st.flick = 1
				local P = S.ground(G.pos(e))
				local from = (u.root.CFrame * CFrame.new(1.2, 2, 0)).Position
				S.warn(P, 4.5, 0.9, cd)
				local speck = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cd, mat = "Sand", pos = from, life = 1.2 })
				S.anim(0.85, function(a)
					local s = (0.3 + 3 * a) * sz
					speck.Size = Vector3.new(s, s, s)
				end)
				S.fly(speck, from, P + UP * 1.5, 0.85, 6, function()
					speck:Destroy()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PUFF!", c = cd, size = 1.2 })
					S.show("smoke", P + UP, { c = cd, n = 10, r = 4 })
					S.hit(u, P, 4.5, 9 * k, { knock = 12, up = 8, slow = 1.5, fx = item.fx, bag = bag })
					S.warn(P, 4.5, 0.65, cd)
					G.after(0.65, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "ETCIU'!", c = c2, size = 1.1 })
						S.hit(u, P, 4.5, 4 * k, { knock = 30, up = 6, fx = item.fx, bag = bag })
						S.say(u.root, "IMPECCABILE.", c2, 1)
					end, "smoking starnuto")
				end)
			end },
			{ 1.3, function()
				st.flick = 0
				S.anim(0.3, function(a)
					st.gp = Vector3.new(1.6, 2.3, 0):Lerp(Vector3.new(3, 3, 1), a)
				end)
			end },
			{ 2.0, function()
				for _, p in ipairs({ knot, bl, br, glove, finger }) do
					if p.Parent then
						S.fade(p, 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "smoking")
		end,
	}
end
