-- BETONIERA (stella F, trap): la betoniera arriva in retromarcia ("BIP... BIP...") col sedere verso il
-- nemico, abbassa lo scivolo e "GLU GLU GLU" rovescia un getto di cemento fresco: a terra si allarga la
-- pozza grigia (l'avviso). "PRESA RAPIDA!": chi c'e' dentro si ritrova chiuso in un blocco di cemento come
-- una statua. Poco dopo "CRACK!" il blocco si spacca e lo sbalza via; la pozza resta e rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CEM = Color3.fromRGB(165, 165, 160)
	local ORANGE = Color3.fromRGB(255, 150, 40)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cc = G.fxColor(item.fx, item.colors[3] or CEM)
			local truck = S.model(item, { height = math.clamp(6 * sz, 5, 8) })
			rec.model = truck
			local h = math.clamp(S.height(truck), 4, 9)
			local R = 5 * sz
			local st = { P = S.ground(spot + dir * 12), blocks = {} }
			-- arriva in retromarcia: il muso guarda via dal nemico, il sedere verso di lui
			local face, Q
			local function placeAt(p)
				if truck.Parent then
					S.place(truck, face + (S.ground(p) - face.Position))
				end
			end
			face = S.face(S.ground(spot), -dir)
			S.place(truck, face)
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 60)
					if e then
						st.P = S.ground(G.pos(e))
					end
					local d = G.flatDir(G.pos(u), st.P)
					Q = S.ground(st.P - d * (h * 1.3 + 3))
					face = S.face(Q, -d)
					st.d = d
					local start = Q - d * 12
					S.say(truck, "BIP... BIP... BIP...", ORANGE, 1)
					S.anim(0.85, function(a)
						placeAt(start:Lerp(Q, S.ease.out(a)))
					end)
				end },
				-- scivolo giu' e getto di cemento: la pozza e' l'avviso
				{ 1.0, function()
					if not okm(rec, truck) then
						return
					end
					local P, d = st.P, st.d
					S.say(truck, "GLU GLU GLU", cc, 0.9)
					S.show("shake", Q, { r = 12, size = 0.4 })
					local chute = S.part({ size = Vector3.new(0.8, 0.25, h * 0.9), color = ORANGE, mat = "Metal", life = 4,
						cf = CFrame.lookAt(Q + UP * h * 0.55 + d * h * 0.6, P + UP * 1.5) * CFrame.new(0, 0, -h * 0.45) })
					st.chute = chute
					S.warn(P, R, 1.0, cc)
					local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = cc, mat = "Concrete", life = 5,
						cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
					st.pud = pud
					S.anim(0.9, function(a)
						if pud.Parent then
							local r = 1 + (R * 2 - 1) * a
							pud.Size = Vector3.new(0.15, r, r)
						end
					end)
					local mouth = chute.Position + d * h * 0.45
					for i = 0, 4 do
						G.after(i * 0.15, function()
							if not okm(rec, truck) then
								return
							end
							local glob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cc, mat = "Concrete", life = 1 })
							S.fly(glob, mouth, P + UP * 0.5 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * R, 0.35, 2, function()
								S.remove(glob)
							end)
						end, "betoniera")
					end
				end },
				-- presa rapida: blocchi di cemento attorno a chi e' nella pozza
				{ 2.0, function()
					if not okm(rec, truck) then
						return
					end
					local P = st.P
					S.show("label", P + UP * 6, { tx = "PRESA RAPIDA!", c = cc, size = 1 })
					local _, list = S.hit(u, P, R, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, math.min(#(list or {}), 4) do
						local v = list[i].u
						S.status(v, "glue", 1.2, 1, u)
						local b = S.part({ size = Vector3.new(4, 1, 4), color = cc, mat = "Concrete", life = 2,
							cf = CFrame.new(S.ground(G.pos(v)) + UP * 0.5) })
						st.blocks[#st.blocks + 1] = { part = b, v = v }
						S.anim(0.25, function(a)
							if b.Parent then
								b.Size = Vector3.new(4, 1 + 6 * a, 4)
								b.CFrame = CFrame.new(S.ground(b.Position) + UP * (0.5 + 3 * a))
							end
						end)
					end
				end },
				-- CRACK!
				{ 3.2, function()
					for i = 1, #st.blocks do
						local b = st.blocks[i]
						if b.part.Parent then
							local p = b.part.Position
							S.remove(b.part)
							S.show("props", p, { mode = "cube", c = cc, n = 8, size = 0.7 })
							S.show("label", p + UP * 5, { tx = "CRACK!", c = cc, size = 1.1 })
							if S.alive(rec) then
								S.hitOne(u, b.v, 7 * k, { knock = 35, up = 18, fx = item.fx, bag = rec })
							end
						end
					end
					if st.chute then
						S.fade(st.chute, 0.4)
					end
				end },
				-- la pozza rallenta ancora un po', poi la betoniera riparte
				{ 3.6, function()
					if not okm(rec, truck) then
						return
					end
					S.loop(function(dt, t)
						if not S.alive(rec) or t > 1.6 then
							return false
						end
						local list = S.targets(u.team, st.P, R)
						for i = 1, #list do
							S.status(list[i].u, "slow", 0.4, 0.5, u)
						end
						return true
					end, 1.7)
					local f0 = S.cf(truck)
					S.say(truck, "BRUUM!", ORANGE, 0.8)
					S.anim(1.4, function(a)
						if truck.Parent then
							S.place(truck, f0 + f0.LookVector * (30 * a * a))
						end
					end)
				end },
				{ 5.2, function()
					if st.pud then
						S.fade(st.pud, 0.3)
					end
				end },
			})
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
				S.remove(rec.model, 0.4)
			end
		end,
	}
end
